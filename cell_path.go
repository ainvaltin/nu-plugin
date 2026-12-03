package nu

import (
	"fmt"
	"math"
	"strconv"
	"strings"
	"unicode"

	"github.com/vmihailenco/msgpack/v5"
)

/*
[CellPath] member types, ie values returned by the Type() method of a [PathMember].
*/
const (
	PathVariantString = 1
	PathVariantInt    = 2
)

/*
PathMember describes [CellPath] member.
*/
type PathMember interface {
	// Type indicates whether the path member is uint or string,
	// return either PathVariantInt or PathVariantString
	Type() uint

	// PathInt returns uint value of the path member, should be called
	// only when Type returns PathVariantInt
	PathInt() uint

	// PathStr returns string value of the path member, should be called
	// only when Type returns PathVariantString
	PathStr() string

	// Optional path members will not cause errors if they can't be
	// accessed - the path access will just return Nothing instead.
	Optional() bool

	// Is the path element case-sensitive (true) or case-insensitive (false).
	CaseSensitive() bool

	Span() Span

	string() string
}

/*
Represents a path into subfields of lists, records, and tables.
*/
type CellPath struct {
	Members []PathMember
	Span    Span
}

func (cp CellPath) String() string {
	items := make([]string, len(cp.Members))
	for i, v := range cp.Members {
		items[i] = v.string()
	}
	return "$." + strings.Join(items, ".")
}

func (cp CellPath) Length() int {
	return len(cp.Members)
}

func (cp *CellPath) AddInteger(value uint, optional bool) *CellPath {
	cp.Members = append(cp.Members, pathItem[uint]{value: value, optional: optional, casing: true})
	return cp
}

func (cp *CellPath) AddIntegerSpan(value uint, optional bool, span Span) {
	cp.Members = append(cp.Members, pathItem[uint]{value: value, optional: optional, casing: true, span: span})
}

func (cp *CellPath) AddString(value string, optional, caseSensitive bool) *CellPath {
	// should we panic when the value is empty string?
	cp.Members = append(cp.Members, pathItem[string]{value: value, optional: optional, casing: caseSensitive})
	return cp
}

func (cp *CellPath) AddStringSpan(value string, optional, caseSensitive bool, span Span) {
	cp.Members = append(cp.Members, pathItem[string]{value: value, optional: optional, casing: caseSensitive, span: span})
}

func (cp *CellPath) decodeMsgpack(dec *msgpack.Decoder, p *Plugin) error {
	s, err := dec.DecodeString()
	if err != nil {
		return fmt.Errorf("decode cell-path string: %w", err)
	}
	if cp.Members, err = decodeCellPath(s); err != nil {
		return fmt.Errorf("parsing cell-path members: %w", err)
	}
	return nil
}

func decodeCellPath(path string) ([]PathMember, error) {
	var res []PathMember
	path = strings.TrimPrefix(path, "$.")
	quoted := false
	for memLen := 0; len(path) > 0; memLen = 0 {
		if quoted = path[0] == '"'; quoted {
			if memLen = strings.IndexRune(path[1:], '"'); memLen == -1 {
				return nil, fmt.Errorf("didn't find closing \" for path member: %s", path)
			}
			memLen += 2
		}
		if idx := strings.IndexRune(path[memLen:], '.'); idx == -1 {
			memLen = len(path)
		} else {
			memLen += idx
		}

		name := path[:memLen]
		if len(path) > memLen {
			memLen++ // skip the separator dot
		}
		path = path[memLen:]

		opt, casing := false, true
		name = strings.TrimRightFunc(name, func(r rune) bool {
			switch r {
			case '!':
				casing = false
			case '?':
				opt = true
			default:
				return false
			}
			return true
		})

		if u64, err := strconv.ParseUint(name, 10, 64); err == nil {
			res = append(res, pathItem[uint]{value: uint(u64), optional: opt, casing: casing})
		} else {
			if quoted {
				name = name[1 : len(name)-1]
			}
			res = append(res, pathItem[string]{value: name, optional: opt, casing: casing})
		}
	}

	return res, nil
}

func (cp *CellPath) encodeMsgpack(enc *msgpack.Encoder, p *Plugin) error {
	items := make([]string, len(cp.Members))
	for i, v := range cp.Members {
		items[i] = v.string()
	}
	return enc.EncodeString("$." + strings.Join(items, "."))
}

type pathItem[T uint | string] struct {
	value    T
	optional bool
	casing   bool // is the (string) member case sensitive?
	span     Span
}

func (pi pathItem[T]) string() string {
	if pi.Type() == PathVariantInt {
		s := strconv.FormatUint(uint64(pi.PathInt()), 10)
		if pi.optional {
			s += "?"
		}
		return s
	}

	s := pi.PathStr()
	quote := ('0' <= s[0] && s[0] <= '9') || strings.ContainsFunc(s, func(r rune) bool {
		return r == '.' || unicode.IsSpace(r)
	})
	if quote {
		s = `"` + s + `"`
	}
	if !pi.casing {
		s += "!"
	}
	if pi.optional {
		s += "?"
	}

	return s
}

func (pi pathItem[T]) Type() uint {
	if _, ok := any(pi.value).(uint); ok {
		return PathVariantInt
	}
	return PathVariantString
}

func (pi pathItem[T]) PathInt() uint {
	if v, ok := any(pi.value).(uint); ok {
		return v
	}
	return math.MaxUint
}

func (pi pathItem[T]) PathStr() string {
	if v, ok := any(pi.value).(string); ok {
		return v
	}
	return ""
}

func (pi pathItem[T]) Optional() bool { return pi.optional }

func (pi pathItem[T]) CaseSensitive() bool { return pi.casing }

func (pi pathItem[T]) Span() Span { return pi.span }

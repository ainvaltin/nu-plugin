use std/assert

def test-base85 [] {
    assert equal (0x[0102030405] | encode base85 | collect) "!<N?+\"T"
    assert equal (0x[0102030405] | encode base85 | decode base85 | into binary) 0x[0102030405]
    assert equal ("some string" | encode base85) "F)Po,+EMXFBl7P"
    assert equal ("some string" | encode base85 | decode base85) "some string"
}

def test-base58 [] {
    assert equal (0x[0102030405] | encode base58) "7bWpTW"
    assert equal (0x[0102030405] | encode base58 | decode base58 | into binary) 0x[0102030405]
    assert equal ("BTC alphabet" | encode base58 -a BTC | decode base58 -a BTC | decode) "BTC alphabet"
    assert equal ("XRP alphabet" | encode base58 -a XRP | decode base58 -a XRP | decode) "XRP alphabet"
    assert equal ("flickr alphabet" | encode base58 -a flickr | decode base58 -a flickr | decode) "flickr alphabet"
}

def test-plist [] {
    assert equal ([1, "test", true] | to plist | from plist) [1, "test", true]
    assert equal ({foo: 10} | to plist | from plist) {foo: 10}
    assert equal ({foo: 10} | to plist -f xml | from plist) {foo: 10}
    assert equal ({foo: 10} | to plist -f gnu | from plist) {foo: 10}
    # we get the foo value back as string!?
    assert equal ({foo: 10} | to plist -f open) "{foo=10;}"
    assert equal ({foo: 10} | to plist -f open | from plist) {foo: "10"}
}

def main [] {
    let tests = [
        { name: "base58", fn: { test-base58 }}
        { name: "base85", fn: { test-base85 }}
        { name: "plist", fn: { test-plist }}
    ]

    for t in $tests {
        print $t.name
        do $t.fn
    }
}

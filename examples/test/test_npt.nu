use std/assert

def error-tests [] {
    let failed = try {
      npt error --type go "simple error"
      false
    } catch {|e|
      assert equal $e.msg "simple error"
      assert ($e.details.code | is-empty) "expected no code"
      true
    }
    if not $failed {
        make error "expected error"
    }

    let failed = try {
      npt error --type nu "nu error"
      false
    } catch {|e|
      assert equal $e.msg "nu error"
      assert equal $e.details.code npt::example::error
      true
    }
    if not $failed {
        make error "expected error"
    }

    mut seen = []
    let failed = try {
      for item in (npt error --list 2 "list error") { $seen = ($seen | append $item) }
      false
    } catch {|e|
      assert equal $e.msg "list error"
      true
    }
    if not $failed {
        make error "expected error"
    }
    assert equal $seen [0, 1]
}

def echo-tests [] {
    assert equal (42 | npt echo) 42
    let vRec = {foo: 10, bar: "test"}
    assert equal (npt echo $vRec) $vRec
    assert equal (npt echo $.0.foo) $.0.foo
}

def what-test [] {
    npt what $.0.bar
    #let r = (npt what $.0.bar | update positional.items {|row| $row.items | reject span })
    #assert equal $r {input: {kind: <nil>}, named: {count: 0, items: []}, positional: {count: 1, items: [[type, Value]; ["nu.CellPath", $.0.bar]]}}
}

def engine-call-tests [] {
    assert (npt engine GetPluginConfig npt | is-empty) "expected GetPluginConfig output to be empty"
    assert (npt engine GetEnvVars | is-not-empty) "expected GetEnvVars output not to be empty"
    assert (npt engine GetHelp | is-not-empty) "expected GetHelp output not to be empty"
    assert equal (npt engine GetCurrentDir) (pwd)

    #assert equal (npt engine GetEnvVar NU_VERSION) '0.117.0'
    assert (npt engine GetEnvVar TEST_NPT_CE | is-empty) "expected GetEnvVar TEST_NPT_CE output to be empty"
    npt engine AddEnvVar TEST_NPT_CE 'some value'
    assert equal (npt engine GetEnvVar TEST_NPT_CE) 'some value'

    assert equal ("bar" | npt engine EvalClosure { | arg | $arg + $in } "foo") "foobar"
    
    assert equal (let a = "test"; metadata $a | get span | npt engine GetSpanContents $in.start $in.end | decode) "\"test\""

    assert equal (npt engine CallDecl ls | where type == file | get name | sort) [Makefile, nu_plugin_bbolt, nu_plugin_encex, nu_plugin_npt, "test_boltval.nu", "test_encex.nu", "test_npt.nu"]
    let ptrn = ("*.nu" | into glob)
    assert equal ((npt engine CallDecl ls $ptrn).name | sort) ["test_boltval.nu", "test_encex.nu", "test_npt.nu"]
    assert equal ((npt engine -n {full-paths: true} CallDecl ls Makefile).name) [/work/Makefile]
}

def main [] {
    let tests = [
        { name: "what test", fn: { what-test }}
        { name: "error test", fn: { error-tests }}
        { name: "echo test", fn: { echo-tests }}
        { name: "engine call test", fn: { engine-call-tests }}
    ]

    for t in $tests {
        print $t.name
        do $t.fn
    }
}
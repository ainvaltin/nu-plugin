use std/assert

def add-delete-bucket [dbName: string] {
    # name as string, root bucket
    let b1 = (boltval $dbName | $in.0 + "bucket A")
    assert equal $b1.name ("bucket A" | into binary)
    assert equal $b1.type "bucket"
    assert equal $b1.size 0
    assert equal ($b1.values | length) 0
    assert equal ($b1.buckets | length) 0

    # name as binary, in the bucket we created above
    let b2 = (boltval $dbName [$b1.name] | $in.0 + 0x[00 01 02])
    assert equal $b2.name 0x[000102]
    assert equal $b2.size 0
    assert equal $b1.size 0 # contains a bucket now, no key/value pairs!
    assert equal ($b1.buckets | length) 1
    assert equal ($b1.values | length) 0

    # invalid type (for name)
    let err = try {
      boltval $dbName | $in.0 + 25
    } catch {|e|
      $e
    }
    assert str contains $err.msg "unsupported value type"

    # delete bucket with binary name
    boltval $dbName $b1.name | $in.0 - 0x[00 01 02]
    assert equal ($b1.buckets | length) 0

    # delete bucket with string name
    boltval $dbName | $in.0 - "bucket A"
}

def add-delete-value [dbName: string] {
    let val = (boltval $dbName | $in.0 + "bucket V" + {key: foo, value: 0x[0102030405]})
    assert equal $val.name ("foo" | into binary)
    assert equal $val.type "value"
    assert equal $val.value 0x[0102030405]
    assert equal $val.size 5b
    assert equal $val.db $dbName
    assert equal $val.item [("bucket V" | into binary) ("foo" | into binary)]

    let bV = (boltval $dbName "bucket V" | $in.0 )
    assert equal $bV.size 1
    assert equal ($bV.values | length) 1
    assert equal ($bV.buckets | length) 0

    # delete value
    boltval $dbName "bucket V" | $in.0 - $val.name
    assert equal $bV.size 0
    assert equal ($bV.values | length) 0
    assert equal ($bV.buckets | length) 0
}

def save-value [dbName: string] {
    let fileName = (pwd | path join value.bin)
    boltval $dbName | $in.0 + "bucket S" + {key: secret, value: 0x[0102030405]}
    boltval $dbName ["bucket S" secret] | $in.0 | save $fileName
    assert equal (open --raw $fileName | into binary) 0x[0102030405]
    rm $fileName
}

def sort-buckets [dbName: string] {
    boltval $dbName | $in.0 + "bucket X"
    boltval $dbName | $in.0 + "bucket E"
    # root bucket names sorted
    let buckets = (boltval $dbName | $in.0.buckets | sort | each {|| $in.name | decode} )
    assert equal $buckets ["bucket E" "bucket S" "bucket V" "bucket X"]
}

def main [] {
    let dbName = (pwd | path join test.db)
    let tests = [
        { name: "db is empty", fn: { assert equal (boltval $dbName | $in.0.buckets) [] } }   
        { name: "add/delete bucket cases", fn: { add-delete-bucket $dbName }}
        { name: "add/delete value test", fn: { add-delete-value $dbName }}
        { name: "save value test", fn: { save-value $dbName }}
        { name: "sort buckets test", fn: { sort-buckets $dbName }}
    ]

    rm -f $dbName

    for t in $tests {
        print $t.name
        do $t.fn
    }

    rm $dbName
}
export def cap2hc [] {
  ls | where name =~ 'cap$' | each {hcxpcapngtool $in.name -o ($in.name + ".hc22000")}
  mkdir hc
  ls | where name =~ "hc22000$" | each {mv $in.name $"hc/($in.name)"}
}

# Use `prop.toml` as a database
# to store prop for files of this folder
export def set-file-arbitary-prop [
  file: string,
  prop: record,
  --config(-c): string = "prop.toml" # TOML
] {

  print $'[set] ($file) -> ($prop)'

  if (not ($file | path exists)) {
    error make {msg: "File not found.", }
    return;
  }
  
  if (not ($config | path exists)) {
    touch $config
    print "No propfile, creating."
  }

  let term = {
    filename: $file,
    prop: $prop,
  }

  print $term

  $term | save --append term
}


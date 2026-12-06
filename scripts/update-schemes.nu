use std

# recursively render yaml as nix and strip `#` prefixes from color values
def to-nix [v, depth: int = 0] {
    if ($v | describe) == "string" {
        let s = if ($v | str starts-with "#") {
            ($v | str trim -lc "#" | str uppercase)
        } else {
            $v
        }
        $"\"($s)\""
    } else {
        let pad = "  " | std repeat $depth | str join ""

        $v
        | transpose key value
        | sort-by key
        | each {|r|
        $"  ($r.key) = (to-nix $r.value ($depth + 1));"
      }
        | prepend "{"
        | append "}"
        | str join $"\n($pad)"
    }
}

let top = git rev-parse --show-toplevel | str trim
let outdir = $top | path join "data" "themes"
mkdir $outdir
# drop stale themes (upstream may rename/remove schemes)
ls $outdir | where type == file | where {|f| $f.name | str ends-with ".nix" } | each {|f| rm $f.name }

# base24 is a superset of base16; when a scheme exists in both, base24 wins
["base16" "base24"]
| each {|sys| glob (["@schemes_src@" $sys "*.yaml"] | path join) | sort }
| flatten
| reduce -f {} {|f, acc| $acc | upsert ($f | path parse | get stem) $f }
| transpose stem f
| sort-by stem
| each {|r|
    (to-nix (open $r.f)) + "\n" | save -f ($outdir | path join ($r.stem + ".nix"))
    '  "' + $r.stem + '" = import ./themes/' + $r.stem + '.nix;'
  }
| prepend "{"
| append "}\n"
| str join "\n"
| save -f ($top | path join "data" "themes.nix")

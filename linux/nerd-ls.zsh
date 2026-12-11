# nerd-ls.zsh — an `ls` with Nerd Font icons, in pure zsh (no dependencies).
#
# Install:   save as ~/.config/zsh/nerd-ls.zsh, then add to ~/.zshrc:
#              source ~/.config/zsh/nerd-ls.zsh
#              alias ls='nls'  ll='nls -l'  la='nls -la'   # optional
# Needs:     a Nerd Font set as your terminal font (https://www.nerdfonts.com)
#
# Usage:     nls [-a] [-A] [-l] [-1] [-t] [-r] [-S] [-d] [-h] [path ...]
#   -a  show all (incl. . and ..)     -A  show hidden, not . and ..
#   -l  long format                   -1  one entry per line
#   -t  sort by modification time     -S  sort by size
#   -r  reverse sort                  -d  list directories first
#   -h  help
#
# By default entries are grouped by type (directories, then files by extension),
# alphabetical within each group. -t and -S turn grouping off.

zmodload -F zsh/stat b:zstat 2>/dev/null
zmodload zsh/datetime 2>/dev/null
typeset -g _NLS_SELF=${(%):-%x}

typeset -gA _NLS_EXT _NLS_NAME

# ── icons by file name ────────────────────────────────────────────────────
_NLS_NAME=(
  .git         $''   .gitignore   $''   .gitattributes $''
  .gitmodules  $''   .github      $''   node_modules   $''
  .zshrc       $''   .bashrc      $''   .profile       $''
  .vimrc       $''   .vim         $''   .config        $''
  .env         $''   Dockerfile   $''   docker-compose.yml $''
  Makefile     $''   CMakeLists.txt $'' LICENSE        $''
  README.md    $''   package.json $''   package-lock.json $''
  Cargo.toml   $''   Cargo.lock   $''   go.mod         $''
  go.sum       $''   Gemfile      $''   requirements.txt $''
  Desktop      $''   Documents    $''   Downloads      $''
  Music        $''   Pictures     $''   Videos         $''
)

# ── icons by extension ────────────────────────────────────────────────────
_NLS_EXT=(
  # code
  sh $''  zsh $''  bash $''  fish $''
  py $''  pyc $''  ipynb $''
  js $''  mjs $''  cjs $''  jsx $''
  ts $''  tsx $''  vue $''  svelte $''
  html $'' htm $'' css $''  scss $'' sass $''
  c $''   h $''    cpp $''  cc $''   hpp $''
  rs $''  go $''   java $'' jar $''  kt $''
  rb $''  php $''  lua $''  swift $'' dart $''
  cs $'󰌛'  hs $''   ex $''   exs $''  erl $''
  r $''   jl $''   scala $'' clj $'' vim $''
  sql $'' db $''   sqlite $''
  # data / config
  json $'' yaml $'' yml $'' toml $'' xml $''
  ini $''  conf $'' cfg $'' env $''  lock $''
  csv $''  tsv $''  xls $'' xlsx $''
  # docs
  md $''   markdown $'' txt $'' log $''
  pdf $''  doc $''  docx $'' ppt $'' pptx $''
  tex $''  epub $''
  # media
  png $''  jpg $''  jpeg $'' gif $'' webp $''
  bmp $''  ico $''  svg $''  heic $''
  mp3 $''  flac $'' wav $''  ogg $'' m4a $''
  mp4 $''  mkv $''  mov $''  avi $'' webm $''
  ttf $''  otf $''  woff $'' woff2 $''
  # archives / binaries
  zip $''  tar $''  gz $''  tgz $'' bz2 $''
  xz $''   7z $''   rar $'' zst $''
  deb $''  rpm $''  dmg $'' iso $'' exe $''
  so $''   dll $''  o $''   a $''
  # misc
  key $''  pem $''  pub $'' crt $''
  diff $'' patch $''
)

typeset -g _NLS_I_DIR=$'' _NLS_I_FILE=$'' _NLS_I_LINK=$'' \
           _NLS_I_EXEC=$'' _NLS_I_HIDDEN_DIR=$'' _NLS_I_TEXT=$'\uf0f6' _NLS_I_BROKEN=$''

# ── helpers ───────────────────────────────────────────────────────────────
_nls_human() {  # bytes -> 1.2K style
  local -F s=$1; local u=(B K M G T P); local i=1
  while (( s >= 1024 && i < 6 )); do (( s /= 1024, i++ )); done
  if (( i == 1 )); then printf '%d%s' $s $u[i]; else printf '%.1f%s' $s $u[i]; fi
}

# sets REPLY_ICON and REPLY_COLOR for path $1 (display name $2)
_nls_style() {
  local p=$1 n=$2 ext=${2:e:l}
  if [[ -L $p ]]; then
    if [[ -e $p ]]; then REPLY_ICON=$_NLS_I_LINK; REPLY_COLOR=$'\e[36m'
    else                 REPLY_ICON=$_NLS_I_BROKEN; REPLY_COLOR=$'\e[31m'; fi
    [[ -d $p ]] && REPLY_ICON=$''
    return
  fi
  if [[ -d $p ]]; then
    REPLY_ICON=${_NLS_NAME[$n]:-$_NLS_I_DIR}; REPLY_COLOR=$'\e[1;34m'; return
  fi
  REPLY_ICON=${_NLS_NAME[$n]:-${_NLS_EXT[$ext]:-}}
  if [[ -x $p ]]; then
    REPLY_COLOR=$'\e[1;32m'; : ${REPLY_ICON:=$_NLS_I_EXEC}
  elif [[ -p $p || -S $p || -b $p || -c $p ]]; then
    REPLY_COLOR=$'\e[33m'; : ${REPLY_ICON:=$''}
  else
    REPLY_COLOR=''
    [[ -z ${${n#.}:e} ]] && : ${REPLY_ICON:=$_NLS_I_TEXT}   # no extension
    : ${REPLY_ICON:=$_NLS_I_FILE}
    case $ext in
      zip|tar|gz|tgz|bz2|xz|7z|rar|zst|deb|rpm|iso|dmg) REPLY_COLOR=$'\e[31m' ;;
      png|jpg|jpeg|gif|webp|bmp|svg|mp4|mkv|mov|mp3|flac|wav) REPLY_COLOR=$'\e[35m' ;;
    esac
  fi
}

# ── list one directory's entries ──────────────────────────────────────────
_nls_render() {   # args: base-dir, then entry names
  local base=$1; shift
  local -a names=("$@") cells; local -a widths
  local n p r=$'\e[0m' cell; local -i w maxw=0

  if (( long )); then
    local -A st ss; local size date lnk dim=$'\e[2m'
    local -i now=$EPOCHSECONDS
    for n in $names; do
      p=$base/$n; [[ $base == . ]] && p=$n; [[ $n == /* ]] && p=$n
      _nls_style $p ${n:t}
      zstat -L -H st -- $p 2>/dev/null || continue      # numeric: size, mtime
      zstat -L -s -H ss -- $p 2>/dev/null               # strings: mode, owner
      if [[ -d $p && ! -L $p ]]; then size='-'; else size=$(_nls_human $st[size]); fi
      if (( now - st[mtime] > 15552000 )); then strftime -s date '%b %e  %Y' $st[mtime]
      else strftime -s date '%b %e %H:%M' $st[mtime]; fi
      lnk=''; [[ -L $p ]] && lnk=" $dim→ $st[link]$r"
      printf '%s %-8s %-8s %6s  %s  %s%s %s%s%s\n' \
        $ss[mode] $ss[uid] $ss[gid] $size "$date" \
        $REPLY_COLOR $REPLY_ICON $n $r "$lnk"
    done
    return
  fi

  for n in $names; do
    p=$base/$n; [[ $base == . ]] && p=$n; [[ $n == /* ]] && p=$n
    _nls_style $p ${n:t}
    cells+=("$REPLY_COLOR$REPLY_ICON $n$r")
    w=$(( ${(m)#n} + 2 ))          # icon (1 col) + space + name
    widths+=($w); (( w > maxw )) && maxw=$w
  done
  (( ${#cells} )) || return 0

  local -i cols=${COLUMNS:-80}
  if (( oneline )) || [[ ! -t 1 ]]; then
    printf '%s\n' "${cells[@]}"; return
  fi
  local -i colw=$(( maxw + 2 ))
  local -i ncol=$(( cols / colw )); (( ncol < 1 )) && ncol=1
  local -i nrow=$(( (${#cells} + ncol - 1) / ncol )) row col i
  for (( row = 1; row <= nrow; row++ )); do
    for (( col = 0; col < ncol; col++ )); do
      i=$(( col * nrow + row )); (( i > ${#cells} )) && break
      printf '%s' "$cells[i]"
      (( i + nrow <= ${#cells} )) && printf '%*s' $(( colw - widths[i] )) ''
    done
    printf '\n'
  done
}

# split entries into type groups and render each; input order is kept within one
_nls_print() {   # args: base-dir, then entry names
  if (( bytime || bysize )); then _nls_render "$@"; return; fi
  local base=$1; shift
  local -a names=("$@") keys order group
  local n p k
  local -i i

  for n in "${names[@]}"; do
    p=$base/$n; [[ $base == . ]] && p=$n; [[ $n == /* ]] && p=$n
    if [[ -d $p ]]; then keys+=0                   # directories
    else keys+="1.${${${n:t}#.}:e:l}"; fi          # .zshrc has no extension
  done

  if (( rev )); then order=(${(Ou)keys}); else order=(${(ou)keys}); fi
  for k in $order; do
    group=()
    for (( i = 1; i <= ${#names}; i++ )); do
      [[ $keys[i] == "$k" ]] && group+=("$names[i]")
    done
    _nls_render $base "${group[@]}"
  done
}

# ── main ──────────────────────────────────────────────────────────────────
nls() {
  emulate -L zsh
  setopt extended_glob null_glob
  local -i all=0 almost=0 long=0 oneline=0 bytime=0 bysize=0 rev=0 dirsfirst=0
  local opt OPTIND=1
  while getopts 'aAl1tSrdh' opt; do
    case $opt in
      a) all=1 ;; A) almost=1 ;; l) long=1 ;; 1) oneline=1 ;;
      t) bytime=1 ;; S) bysize=1 ;; r) rev=1 ;; d) dirsfirst=1 ;;
      h) sed -n '2,/^$/s/^# \{0,1\}//p' $_NLS_SELF 2>/dev/null \
           || print 'usage: nls [-aAl1tSrd] [path ...]'; return 0 ;;
      *) return 2 ;;
    esac
  done
  shift $(( OPTIND - 1 ))
  (( $# )) || set -- .

  # glob qualifiers: N=nullglob, D=dotfiles, sort by name/mtime/size
  local q='N'
  (( all || almost )) && q+='D'
  if   (( bytime )); then q+='om'
  elif (( bysize )); then q+='OL'
  else                    q+='on'; fi
  (( rev )) && q=${q/o/X} && q=${q/O/o} && q=${q/X/O}

  local -a files dirs entries d_entries f_entries
  local arg
  local -i ret=0
  for arg in "$@"; do
    if [[ -d $arg && ! ( -L $arg && $long -eq 1 ) ]]; then dirs+=$arg
    elif [[ -e $arg || -L $arg ]]; then files+=$arg
    else print -u2 "nls: cannot access '$arg': No such file or directory"; ret=2; fi
  done

  (( ${#files} )) && _nls_print . $files
  local -i multi=$(( ${#dirs} + ${#files} > 1 )) first=$(( ${#files} == 0 ))
  for arg in $dirs; do
    (( first )) || print; first=0
    (( multi )) && print -P "%B${arg//\%/%%}:%b"
    entries=( $arg/*(${~q}:t) )
    (( all )) && entries=(. .. $entries)
    if (( dirsfirst )); then
      d_entries=( $arg/*(${~q}/:t) ); (( all )) && d_entries=(. .. $d_entries)
      f_entries=( ${entries:|d_entries} )
      entries=( $d_entries $f_entries )
    fi
    _nls_print $arg $entries
  done
  return ret
}

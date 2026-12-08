#!/bin/sh
a=${1#\#}
mkdir -p "$HOME/.config/foot"
cat > "$HOME/.config/foot/tool-colors.ini" <<END
[colors-dark]
alpha=0.82
blur=yes
foreground=c8c3e0
background=0d0b14
selection-foreground=ffffff
selection-background=2a2640
cursor=0d0b14 $a
urls=$a
regular0=2a2640
regular1=e06c75
regular2=98c379
regular3=e5c07b
regular4=7aa2f7
regular5=c792ea
regular6=70c0ca
regular7=c8c3e0
bright0=6b6785
bright1=f08890
bright2=b1d99a
bright3=f0d399
bright4=9bb8f9
bright5=d8aff2
bright6=93d6de
bright7=ffffff
16=$a
END

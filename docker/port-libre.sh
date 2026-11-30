#!/bin/sh
# Avant "make simple" : le mongo du cours publie 127.0.0.1:27017. Si un
# MongoDB installe sur l'ordinateur ecoute deja sur ce port, docker compose
# echoue ("address already in use") au milieu de ses lignes, le mongo du
# cours ne demarre pas, et la console (8822) non plus : on le dit avant.
# Le port tenu par un conteneur, c'est la pile deja lancee : rien a dire.
PORT=${1:-27017}
bash -c "exec 3<>/dev/tcp/127.0.0.1/$PORT" 2>/dev/null || exit 0
docker ps --format '{{.Ports}}' 2>/dev/null | grep -q ":$PORT->" && exit 0
case "$(uname -s)" in
  Darwin) ARRET='brew services stop mongodb-community' ;;
  *)      ARRET='sudo systemctl stop mongod' ;;
esac
printf '\n  Le port %s est deja pris : un MongoDB tourne deja sur cet ordinateur.\n' "$PORT"
printf "  Le MongoDB du cours a besoin de ce port ; arretez l'autre le temps du cours :\n\n"
printf '      %s\n\n' "$ARRET"
printf '  puis relancez : make simple\n\n'
exit 1

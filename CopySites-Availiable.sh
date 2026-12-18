#!/bin/bash

set -e

function bashWrite {
  GLOBAL_VERBOSE_LEVEL=$1
  LOCAL_VERBOSE=$2
  TEXT=$3
  if [[ $GLOBAL_VERBOSE_LEVEL -ge $LOCAL_VERBOSE ]]
  then
    echo "$TEXT"
  fi
}

function processFile {
  fullpath=$1
  FILENAME=$(basename "$fullpath")
  bashWrite $VERBOSE_LEVEL 2 "VERBOSE: --------------"
  bashWrite $VERBOSE_LEVEL 2 "VERBOSE: processing file: $fullpath"
  bashWrite $VERBOSE_LEVEL 2 "VERBOSE: copy $fullpath to /etc/nginx/sites-available/"
  cp "$fullpath" /etc/nginx/sites-available/

  SIMLINKPATH="/etc/nginx/sites-enabled/$FILENAME"
  bashWrite $VERBOSE_LEVEL 2 "VERBOSE: symlink path: $SIMLINKPATH"
  if [[ -e $SIMLINKPATH ]]; then
    bashWrite $VERBOSE_LEVEL 2 "VERBOSE: symlink already exists"
  else
    bashWrite $VERBOSE_LEVEL 2 "VERBOSE: creating symlink"
    ln -s "/etc/nginx/sites-available/$FILENAME" /etc/nginx/sites-enabled/
  fi
  echo "$FILENAME - Deployed (wildcard SSL)."
}

VERBOSE_LEVEL=1
if [ $# -ge 1 ]; then
  VERBOSE_LEVEL=$1
fi
bashWrite $VERBOSE_LEVEL 2 "Verbose level: $VERBOSE_LEVEL"

if ! command -v nginx >/dev/null 2>&1; then
  echo "ERROR: 'nginx' is not installed on this machine. Run init.003.install-wildcard-ssl.sh first."
  exit 1
fi

if [[ ! -f /etc/nginx/ssl/productivitytools.top/fullchain.pem || ! -f /etc/nginx/ssl/productivitytools.top/privkey.pem ]]; then
  echo "ERROR: Wildcard SSL certificate not found in /etc/nginx/ssl/productivitytools.top/. Run init.003.install-wildcard-ssl.sh first."
  exit 1
fi

if [[ -d "./conf.d" ]]; then
  rm -f /etc/nginx/conf.d/servicestatus-cors-map.conf
  mkdir -p /etc/nginx/sites-enabled
  cp ./conf.d/servicestatus-cors-map.conf /etc/nginx/sites-enabled/00-servicestatus-cors-map.conf
  bashWrite $VERBOSE_LEVEL 2 "VERBOSE: installed /etc/nginx/sites-enabled/00-servicestatus-cors-map.conf"
fi

if [[ -d "./snippets" ]]; then
  mkdir -p /etc/nginx/snippets
  cp ./snippets/* /etc/nginx/snippets/
  bashWrite $VERBOSE_LEVEL 2 "VERBOSE: copied ./snippets/* to /etc/nginx/snippets/"
fi

if [ $# -eq 2 ]; then
  FILE_TO_PROCESS=$2
  bashWrite $VERBOSE_LEVEL 2 "File to process $FILE_TO_PROCESS"
  filePath="./sites-available/$FILE_TO_PROCESS"
  bashWrite $VERBOSE_LEVEL 2 "File Path: $filePath"
  processFile "$filePath"
else
  for fullpath in ./sites-available/*; do
    processFile "$fullpath"
  done
fi

sudo nginx -t
sudo nginx -s reload
echo "Nginx configuration tested and reloaded successfully."

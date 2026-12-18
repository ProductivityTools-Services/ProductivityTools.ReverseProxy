#!/bin/bash

function bashWrite {
  GLOBAL_VERBOSE_LEVEL=$1
  LOCAL_VERBOSE=$2
  TEXT=$3
  if [[ $GLOBAL_VERBOSE_LEVEL -ge $LOCAL_VERBOSE ]]
  then
  echo $TEXT
  fi
}

function writeSuccess {
  FILENAME=$1
  SUCCESSTEXT=$2
  if [[ $SUCCESSTEXT =~ "Congratulations! You have successfully enabled HTTPS on" || $SUCCESSTEXT =~ "Certificate not yet due for renewal" ]]; then 
    # Extract "Certificate not yet due for renewal" or simple status message
    if [[ $SUCCESSTEXT =~ "Certificate not yet due for renewal" ]]; then
      echo "$FILENAME - Certificate not yet due for renewal. Deploying certificate successfully deployed."
    else
      echo "$FILENAME - Successfully enabled HTTPS."
    fi
  else
    echo "ERROR for $FILENAME!!!!!"
    echo "$SUCCESSTEXT"
  fi
}

function processFile {
 fullpath=$1
 FILENAME=$(basename $fullpath)
 bashWrite $VERBOSE_LEVEL 2 "VERBOSE: --------------"
 bashWrite $VERBOSE_LEVEL 2 "VERBOSE: processing file: $fullpath"
 bashWrite $VERBOSE_LEVEL 2 "VERBOSE: copy $fullpath to sites-available"
 cp $fullpath /etc/nginx/sites-available/
 bashWrite $VERBOSE_LEVEL 2 "VERBOSE: only filename: $FILENAME"
 bashWrite $VERBOSE_LEVEL 2 "VERBOSE: creating ln for $FILENAME"

 SITEENABLEDPATH="/etc/nginx/sites-availiable/$FILENAME"
 bashWrite $VERBOSE_LEVEL 2 "VERBOSE: site enabled path:$SITEENABLEDPATH"
 SIMLINKPATH="/etc/nginx/sites-enabled/$FILENAME"
 bashWrite $VERBOSE_LEVEL 2 "VERBOSE: simlink path: $SIMLINKPATH"
 if [[ -e $SIMLINKPATH ]]; then
  bashWrite $VERBOSE_LEVEL 2 "VERBOSE: simlink already  exists"
 else
  bashWrite $VERBOSE_LEVEL 2 "VERBOSE: File does not exist, creating simlink"
  ln -s "/etc/nginx/sites-available/$FILENAME" /etc/nginx/sites-enabled
 fi 
  cert_out=$(sudo certbot --nginx -d $FILENAME --reinstall 2>&1)
  writeSuccess "$FILENAME" "$cert_out"
}

VERBOSE_LEVEL=1
if [ $# -ge 1 ];
  then
    VERBOSE_LEVEL=$1
fi
bashWrite $VERBOSE_LEVEL 2 "Verbose level: $VERBOSE_LEVEL"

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

FILE_TO_PROCESS=''
if [ $# -eq 2 ]
  then
    FILE_TO_PROCESS=$2
    bashWrite $VERBOSE_LEVEL 2 "File to process $FILE_TO_PROCESS"
    filePath="./sites-available/$FILE_TO_PROCESS"
    bashWrite $VERBOSE_LEVEL 2 "File Path: $filePath"
    processFile $filePath
  else
  FILES="./sites-available/*"
  bashWrite $VERBOSE_LEVEL 2 "$FILES"

  for fullpath in $FILES;
  do
    processFile $fullpath
  done
fi





a=$(sudo nginx -t 2>&1)
echo "$a"

a=$(sudo nginx -s reload 2>&1)
echo "$a"
bashWrite VERBOSE_LEVEL 2 "VERBOSE: /etc/nginx/sites-enabled/ content:"


#cp -R ./sites-available/.  /etc/nginx/sites-available/



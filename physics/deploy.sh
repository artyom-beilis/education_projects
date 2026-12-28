#!/bin/bash

win_pack=/home/artik/Projects/education_projects/deploy_windows/love-11.5-win64

rm -f pack.zip

name=$1
ddir=deploy/$name
rm -fr $ddir
mkdir $ddir || exit 1
cd $name || exit 1
if [ -d assets ]
then
    zip ../pack.zip -r main.lua assets  || exit 1
else
    zip ../pack.zip main.lua || exit 1
fi
cd .. 
cp pack.zip deploy/$name.love || exit 1
cp $name/readme.md $ddir
cat  $win_pack/love.exe pack.zip  >$ddir/$name.exe
cp $win_pack/*.dll $win_pack/*.txt $ddir ||  exit 1
cp $name/readme.md $ddir/$name-reame.txt || exut 1
cd deploy || exit 1
zip $name.zip -r $name || exit 1
rm -r $name ||  exit 1

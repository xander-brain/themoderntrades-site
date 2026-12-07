#!/bin/bash
W=/private/tmp/claude-501/s/171303513197/scratchpad/video; cd $W
VOL="if(lt(t,15.2),0.5,if(lt(t,15.8),0.5-(t-15.2)/0.6*0.44,if(lt(t,39.8),0.06,if(lt(t,40.4),0.06+(t-39.8)/0.6*0.64,0.7))))"
for i in 1 2 3; do
  ffmpeg -v error -y -i draft.mp4 -i music/m$i.mp3 -filter_complex "[1:a]loudnorm=I=-18:TP=-2,atrim=0:56.1,asetpts=PTS-STARTPTS,volume='$VOL':eval=frame,afade=t=out:st=54.4:d=1.7[m];[0:a][m]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.89[a]" -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 192k -movflags +faststart "draft2_music$i.mp4"
  ffmpeg -v error -y -i "draft2_music$i.mp4" -vf scale=720:1280 -c:v libx264 -crf 27 -preset fast -c:a aac -b:a 128k -movflags +faststart "TMT video - music $i (phone preview).mp4"
done
ls -la *phone*

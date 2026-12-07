#!/bin/bash
set -e
W=/private/tmp/claude-501/s/171303513197/scratchpad/video; D=~/Downloads; cd $W; mkdir -p seg
V="-c:v libx264 -preset fast -crf 20 -pix_fmt yuv420p -r 30 -c:a aac -ar 48000 -ac 2 -b:a 160k"
VF="scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,setsar=1"
ffmpeg -v error -y -i $D/IMG_0961.MOV -i cap/cap_a.png -filter_complex "[0:v]$VF[v];[v][1:v]overlay=0:0[o]" -map "[o]" -map 0:a -af "loudnorm=I=-16:TP=-1.5" $V seg/s1.mp4
i=0
for spec in "IMG_0957 1.0 1.5" "IMG_0965 2.0 1.6" "IMG_0954 1.0 1.6" "IMG_0972 1.0 1.6" "IMG_0981 1.0 1.6"; do
  set -- $spec; i=$((i+1))
  ffmpeg -v error -y -ss $2 -t $3 -i $D/$1.MOV -vf "$VF" -af "volume=-8dB" $V seg/b$i.mp4
done
ffmpeg -v error -y -ss 2.0 -t 1.6 -i $D/IMG_0979.MOV -vf "$VF,setpts=2*PTS,fps=30" -af "atempo=0.5,volume=-8dB" $V seg/b6.mp4
printf "file 'b1.mp4'\nfile 'b2.mp4'\nfile 'b3.mp4'\nfile 'b6.mp4'\nfile 'b4.mp4'\nfile 'b5.mp4'\n" > seg/bl.txt
ffmpeg -v error -y -f concat -safe 0 -i seg/bl.txt $V seg/s2.mp4
ffmpeg -v error -y -ss 6.0 -t 24.5 -i $D/IMG_0143.MOV -ss 2.0 -t 24.5 -i "$D/ScreenRecording_12-07-2026 17-15-48_1.MP4" -i cap/cap_b.png -filter_complex "[0:v]$VF[bg];[1:v]scale=360:-2,pad=iw+12:ih+12:6:6:white[ins];[bg][ins]overlay=W-w-40:120[t];[t][2:v]overlay=0:0:enable='lt(t,5)'[o]" -map "[o]" -map 0:a -af "loudnorm=I=-16:TP=-1.5" $V seg/s3.mp4
ffmpeg -v error -y -loop 1 -t 6 -i C_sheet.jpg -i cap/cap_c.png -f lavfi -t 6 -i anullsrc=r=48000:cl=stereo -filter_complex "color=c=0x0f1f38:s=1080x1920:d=6[bg];[0:v]crop=922:259:190:176,scale=1080:-2,drawbox=x=0:y=265:w=1080:h=40:color=white:t=fill:enable='lt(t,1.2)'[sh];[bg][sh]overlay=0:720[t];[t][1:v]overlay=0:0[o]" -map "[o]" -map 2:a $V -shortest seg/s4.mp4
ffmpeg -v error -y -loop 1 -t 6 -i D_invoice.png -i cap/cap_d.png -f lavfi -t 6 -i anullsrc=r=48000:cl=stereo -filter_complex "color=c=0x0f1f38:s=1080x1920:d=6[bg];[0:v]crop=1700:1000:115:120,scale=1040:-2,pad=iw+20:ih+20:10:10:white[inv];[bg][inv]overlay=(W-w)/2:560[t];[t][1:v]overlay=0:0[o]" -map "[o]" -map 2:a $V -shortest seg/s5.mp4
ffmpeg -v error -y -loop 1 -t 4 -i cap/end.png -f lavfi -t 4 -i anullsrc=r=48000:cl=stereo -map 0:v -map 1:a -vf "scale=1080:1920,setsar=1" $V -shortest seg/s6.mp4
printf "file 's1.mp4'\nfile 's2.mp4'\nfile 's3.mp4'\nfile 's4.mp4'\nfile 's5.mp4'\nfile 's6.mp4'\n" > seg/all.txt
ffmpeg -v error -y -f concat -safe 0 -i seg/all.txt -c:v libx264 -preset medium -crf 21 -pix_fmt yuv420p -c:a aac -b:a 160k -movflags +faststart draft.mp4
for s in seg/s*.mp4 draft.mp4; do echo "$s $(ffprobe -v error -show_entries format=duration -of csv=p=0 $s)"; done

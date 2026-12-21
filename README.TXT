ytplaylistid.sh - extract YouTube IDs from audio/video filenames (with or without brackets).
group by folder, split into batches of max 49 IDs, print watch_videos links.
usage: ytplaylistid.sh <targetdir>

usecase: this is simply personal projects, i need tool that recreate my offline playlist which i previously downloaded from youtube music back to online

for example if you have 10 music downloaded from Seal or YTDLnis in directory A, named "song1 [abcdefg].mp3" and "song2 [hijklmn].mp3" and want to put back in online, this script will create url like "https://www.youtube.com/watch_videos?video_ids=abcdefg,hijklmn" for you to make easy to save it again

please note that 1 url only can contain ~50 IDs, thats why if you have audio/video file more than 50 in 1 target folder this script will make batched url, 1 url containing 49, then url 2, url 3 and so on, so all of your playlist/file is covered
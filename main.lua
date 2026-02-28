-- name: JUKEBOX [WIP]
-- description: Play custom music n' shit. probably only good for very specific things like bowling. -IncredibleHolc

------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Audio Streams
------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---------- Vars ----------
local currentIndex = 1
local length
local prevLength = 0
local nowPlaying = nil

---------- Setlist ----------
song2 = audio_stream_load("song2.ogg")
song3 = audio_stream_load("song3.ogg")
song4 = audio_stream_load("song4.ogg")
song5 = audio_stream_load("song5.ogg")
song6 = audio_stream_load("song6.ogg")

local setlist = {
	{songname = "AC/DC - Shook me all night long",     data = song2,  volume = 0.9},
	{songname = "Motley Crue - Kickstart my heart",    data = song3,  volume = 0.6},
	{songname = "Living Colour - Cult of Personality", data = song4,  volume = 0.9},
	{songname = "EVH - Ain't talkin' bout love",       data = song5,  volume = 0.9},
	{songname = "KISS - Rock n' roll all night",       data = song6,  volume = 1  },
}

---------- Helper Funcs ----------
local function play_song(index)
	if nowPlaying then
		stream_stop()
	end
    prevLength = 0
    nowPlaying = setlist[index]
	audio_stream_play(nowPlaying.data, true, nowPlaying.volume)
end

local function next_song()
	currentIndex = currentIndex + 1
	if currentIndex > #setlist then
		currentIndex = 1 -- wrap around
	end
	play_song(currentIndex)
end

function stream_stop()
	for i = 1, #setlist do
		audio_stream_stop(setlist[i].data)
	end
	nowPlaying = nil
end

function stream_stop_and_play_next()
	for i = 1, #setlist do
		audio_stream_stop(setlist[i].data)
	end
	nowPlaying = nil
	next_song()
end

local function format_time(seconds)
    seconds = math.floor(seconds)
    local minutes = math.floor(seconds / 60)
    local secs = seconds % 60
    return string.format("%d:%02d", minutes, secs)
end

---------------------------------------------------------------------
local function test()
    local m = gMarioStates[0]
	if (m.controller.buttonPressed & R_JPAD) ~= 0 then
		length = 0
		prevLength = 0
		next_song()
		return
    end

    if not nowPlaying then return end

    length = audio_stream_get_position(nowPlaying.data)
	local time = format_time(length)
	local string = "Now Playing: "..tostring(nowPlaying.songname).." - "..tostring(time)
	djui_hud_set_font(FONT_SPECIAL)
	djui_hud_print_text(string, 0, djui_hud_get_screen_height()/2, 0.5)
    --local string2 = "Length: "..tostring(length).."prevLength: "..tostring(prevLength)
	--djui_hud_print_text(string2, 0, djui_hud_get_screen_height()/2.2, 0.5)

    -- Detect end of audio stream and start playing the next song
    if length > prevLength then
        prevLength = length
    elseif length == prevLength and length > 0 then
		length = 0
		prevLength = 0
        stream_stop_and_play_next()
    end
end

hook_event(HOOK_ON_HUD_RENDER, test)
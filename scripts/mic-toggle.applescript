-- mic-toggle.applescript (muse-mic-toggle)
-- Pure toggle: run once -> mute (input volume to 0); run again -> restore
-- the volume from before muting.
--
-- Argument 1 (optional): gate app process name, default "Muse".
-- If the gate app is not running, do nothing and exit quietly.
-- Pass an empty string to disable the gate.
-- The current volume is saved to ~/.muse-mic-toggle/state.txt before muting
-- and read back on restore; if the state file is missing/invalid, restore 100.
-- Every run appends one line to ~/.muse-mic-toggle/toggle.log.

on run argv
	set gateApp to "Muse"
	if (count of argv) > 0 then set gateApp to (item 1 of argv) as text

	set homePath to POSIX path of (path to home folder)
	set stateFile to homePath & ".muse-mic-toggle/state.txt"
	set logFile to homePath & ".muse-mic-toggle/toggle.log"

	set ts to do shell script "date '+%Y-%m-%d %H:%M:%S'"
	set gateOK to true
	if gateApp is not "" then
		set gateOK to false
		tell application "System Events"
			if exists process gateApp then set gateOK to true
		end tell
	end if

	set beforeVol to input volume of (get volume settings)
	if gateOK then
		if beforeVol is 0 then
			set savedVol to 100
			try
				set savedVol to (do shell script "cat " & quoted form of stateFile) as integer
			end try
			if savedVol is 0 then set savedVol to 100
			set volume input volume savedVol
		else
			do shell script "echo " & beforeVol & " > " & quoted form of stateFile
			set volume input volume 0
		end if
	end if
	set afterVol to input volume of (get volume settings)
	do shell script "echo " & ts & " gate=" & gateApp & " gateOK=" & gateOK & " before=" & beforeVol & " after=" & afterVol & " >> " & quoted form of logFile
end run

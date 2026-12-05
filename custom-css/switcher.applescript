-- Tana CSS Switcher: pick a theme, it rewrites custom.css and reloads Tana.
on run
	set sh to quoted form of (POSIX path of (path to me) & "Contents/Resources/tana-css-switch.sh")
	repeat
		set themeLines to paragraphs of (do shell script sh & " list")
		set statusLines to paragraphs of (do shell script sh & " status")
		set activeLight to text 7 thru -1 of item 1 of statusLines
		set activeDark to text 6 thru -1 of item 2 of statusLines
		set cssOn to (item 3 of statusLines) ends with "on"
		set labels to {}
		set ids to {}
		repeat with aLine in themeLines
			if (aLine as text) is not "" then
				set AppleScript's text item delimiters to tab
				set f to text items of (aLine as text)
				set AppleScript's text item delimiters to ""
				set tid to item 1 of f
				set mk to "     "
				if cssOn and (tid is activeLight or tid is activeDark) then set mk to "●   "
				set end of labels to mk & item 3 of f & "  (" & item 2 of f & ")"
				set end of ids to tid
			end if
		end repeat
		set offLabel to "—   Turn custom CSS off"
		set end of labels to offLabel
		set pick to choose from list labels with title "Tana CSS Switcher" with prompt "● = active. Tana uses the light theme in light mode and the dark theme in dark mode." OK button name "Apply" cancel button name "Quit"
		if pick is false then exit repeat
		set pick to item 1 of pick
		if pick is offLabel then
			do shell script sh & " off"
		else
			repeat with i from 1 to count of labels
				if item i of labels is pick then do shell script sh & " apply " & quoted form of (item i of ids)
			end repeat
		end if
		my reloadTana()
	end repeat
end run

on reloadTana()
	try
		if application id "inc.tana.desktop" is running then
			tell application id "inc.tana.desktop" to activate
			delay 0.4
			tell application "System Events" to keystroke "r" using command down
			delay 0.6
		end if
	on error
		display notification "Press ⌘R in Tana to reload" with title "Tana CSS Switcher"
	end try
end reloadTana

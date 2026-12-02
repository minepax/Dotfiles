--##################
--## MY PROGRAMS ###
--##################

terminal = "kitty"
fileManager = "nautilus"
browser = "zen-browser"
systemMonitor = "missioncenter"
appMenu = "pkill rofi || rofi -show combi -combi-modi 'drun' -modi combi -threads 4 -mem-cache-size 32 -theme-str 'window { width: 34ch; } mainbox { children: [ textbox-title, inputbar, listview ]; } textbox-title { content: \"Apps\"; }' -theme-str 'entry { placeholder: \"Search Apps...\"; }'"
fileSearch =
	"pkill rofi || rofi -show combi -combi-modi 'files:~/.local/bin/rofi-file-search.sh' -modi combi -threads 4 -mem-cache-size 32 -theme-str 'mainbox { children: [ textbox-title, inputbar, listview ]; } textbox-title { content: \"Files\"; }' -theme-str 'entry { placeholder: \"Search Files...\"; }'"
calculator =
	"pkill rofi || rofi -show calc -modi calc -no-show-match -no-history -theme-str 'window { width:500px; } mainbox { children: [ inputbar, message ]; }' -theme-str 'entry { placeholder: \"Calculate...\"; }'"
execScripts =
	"pkill rofi || find ~/.local/bin -maxdepth 1 -type f -executable -printf '%f\n' | rofi -dmenu -no-show-icons -theme-str 'window { width: 30ch; } mainbox { children: [ textbox-title, inputbar, listview ]; } textbox-title { content: \"Scripts\"; }' -theme-str 'entry { placeholder: \"Search Scripts...\"; }' | xargs -r -I % bash -c '~/.local/bin/'%''"
powerMenu = "pkill rofi || ~/.local/bin/rofi-power-menu.sh"
displayManager = "pkill rofi || ~/.local/bin/rofi-display-manager.sh"
powerProfilesManager = "pkill rofi || ~/.local/bin/rofi-power-profiles-manager.sh"
// Disposition Sola OS, appliquée à la première ouverture de session de chaque utilisateur :
// barre de menus en haut (menu Sola, menu global, icônes système, horloge) et dock en bas.

var wallpaper = "/usr/share/wallpapers/Sola/";

// --- Bureau : fond d'écran Sola -------------------------------------------
var desktopsArray = desktopsForActivity(currentActivity());
for (var j = 0; j < desktopsArray.length; j++) {
    var desk = desktopsArray[j];
    desk.wallpaperPlugin = "org.kde.image";
    desk.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desk.writeConfig("Image", wallpaper);
    desk.writeConfig("PreviewImage", wallpaper);
}

// --- Barre de menus (en haut) -----------------------------------------------
var top = new Panel;
top.location = "top";
top.height = Math.round(gridUnit * 1.5);
top.floating = false;
top.hiding = "none";

var menu = top.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("icon", "sola-logo-symbolic");
menu.writeConfig("favoritesPortedToKAstats", true);

top.addWidget("org.kde.plasma.appmenu");
top.addWidget("org.kde.plasma.panelspacer");
top.addWidget("org.kde.plasma.systemtray");

var clock = top.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateDisplayFormat", 1);          // date à côté de l'heure
clock.writeConfig("dateFormat", "custom");
clock.writeConfig("customDateFormat", "ddd d MMM");
clock.writeConfig("use24hFormat", 2);

// --- Dock (en bas) ----------------------------------------------------------
var launchers = [
    "applications:org.kde.dolphin.desktop",
    "applications:firefox.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:org.kde.kate.desktop",
    "applications:systemsettings.desktop"
];
// Sur la clé USB uniquement : l'installateur en premier.
if (applicationExists("sola-install.desktop")) {
    launchers.unshift("applications:sola-install.desktop");
}

var dock = new Panel;
dock.location = "bottom";
dock.height = Math.round(gridUnit * 3.4);
dock.lengthMode = "fit";
dock.alignment = "center";
dock.floating = true;
dock.hiding = "dodgewindows";

var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", launchers);
tasks.writeConfig("showOnlyCurrentDesktop", false);
tasks.writeConfig("showOnlyCurrentActivity", false);
tasks.writeConfig("indicateAudioStreams", true);
tasks.writeConfig("iconSpacing", 1);
tasks.writeConfig("maxStripes", 1);

dock.addWidget("org.kde.plasma.marginsseparator");
dock.addWidget("org.kde.plasma.trash");

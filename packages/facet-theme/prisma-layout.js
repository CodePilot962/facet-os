// Facet OS – Layout "Prisma"
// Leiste oben (Logo-Startmenü links, Uhr mittig, Tray rechts)
// und ein schwebendes Dock unten mittig.

var wallpaper = "file:///usr/share/wallpapers/FacetAchat/";

// Hintergrund für alle Bildschirme
desktopsForActivity(currentActivity()).forEach(function (desktop) {
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", wallpaper);
});

// --- Leiste oben ---
var bar = new Panel;
bar.location = "top";
bar.height = Math.round(gridUnit * 1.6);
try { bar.floating = false; } catch (e) {}

var menu = bar.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("icon", "facet-logo");
menu.writeConfig("favoritesDisplay", 0);      // angeheftete Apps als Raster
menu.writeConfig("applicationsDisplay", 0);

bar.addWidget("org.kde.plasma.panelspacer");

var clock = bar.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateFormat", "shortDate");

bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("org.kde.plasma.systemtray");

// --- Dock unten ---
var dock = new Panel;
dock.location = "bottom";
dock.alignment = "center";
dock.height = Math.round(gridUnit * 3);
dock.hiding = "dodgewindows";
try { dock.floating = true; } catch (e) {}
try { dock.lengthMode = "fit"; } catch (e) {}

var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:firefox.desktop",
    "applications:org.kde.dolphin.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:org.kde.discover.desktop",
    "applications:systemsettings.desktop"
]);
tasks.writeConfig("showOnlyCurrentDesktop", false);
tasks.writeConfig("iconSpacing", 1);

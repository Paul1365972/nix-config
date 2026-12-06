.pragma library
.import "Styles.js" as Styles

var wallpapers = { higan: "higan.jpg", tsuki: "tsuki.png" };

function builtIn(wallpaperDirectory) {
    return Styles.list.map(style => Object.assign({
        id: style.key,
        name: style.name,
        style: style.key,
        wallpaper: wallpapers[style.key] ? wallpaperDirectory + "/" + wallpapers[style.key] : ""
    }, style.defaults));
}

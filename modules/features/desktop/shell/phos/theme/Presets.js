.pragma library
.import "Styles.js" as Styles

function builtIn(wallpaperDirectory) {
    return Styles.list.map(style => Object.assign({
        id: style.key,
        name: style.name,
        style: style.key,
        wallpaper: style.wallpaper ? wallpaperDirectory + "/" + style.wallpaper : ""
    }, style.defaults));
}

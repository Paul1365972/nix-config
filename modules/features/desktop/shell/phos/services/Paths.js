.pragma library

var kinds = [
    { icon: "image", themed: "image-x-generic", pattern: /\.(jpe?g|png|webp|gif|bmp|svg|avif|heic)$/i },
    { icon: "movie", themed: "video-x-generic", pattern: /\.(mp4|mkv|webm|mov|avi)$/i },
    { icon: "music_note", themed: "audio-x-generic", pattern: /\.(mp3|flac|ogg|opus|wav|m4a)$/i },
    { icon: "folder_zip", themed: "package-x-generic", pattern: /\.(zip|tar|gz|xz|zst|7z|rar)$/i },
    { icon: "picture_as_pdf", themed: "application-pdf", pattern: /\.pdf$/i },
    { icon: "description", themed: "text-x-generic", pattern: /\.(txt|md|docx?|odt|rtf|csv|xlsx?|json|toml|ya?ml|nix|lua|qml|py|rs|ts|js|sh)$/i }
];
var folderKind = { icon: "folder", themed: "folder" };
var plainKind = { icon: "draft", themed: "text-x-generic" };
var pictures = ["jpg", "jpeg", "png", "webp", "gif", "bmp"];
var picturePattern = new RegExp("\\.(" + pictures.join("|") + ")$", "i");

function fromUrl(url) {
    var text = String(url).trim();
    if (text.startsWith("/"))
        return text;
    return text.startsWith("file://") ? decodeURIComponent(text.slice(7)) : "";
}

function toUrl(path) {
    return "file://" + path.split("/").map(encodeURIComponent).join("/");
}

function name(path) {
    return path.replace(/\/+$/, "").split("/").pop();
}

function folder(path) {
    return path.replace(/\/+$/, "").split("/").slice(0, -1).join("/") || "/";
}

function isPicture(path) {
    return picturePattern.test(path);
}

function kind(path, isFolder) {
    return isFolder ? folderKind : kinds.find(candidate => candidate.pattern.test(path)) || plainKind;
}

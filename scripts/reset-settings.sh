# Resets Tilix-NG settings to default for testing purposes
gsettings list-schemas | grep TilixNG | xargs -n 1 gsettings reset-recursively
dconf list /com/gexperts/TilixNG/profiles/ | xargs -I {} dconf reset -f "/com/gexperts/TilixNG/profiles/"{}

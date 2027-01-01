# Resets Tilix-Next settings to default for testing purposes
gsettings list-schemas | grep TilixNext | xargs -n 1 gsettings reset-recursively
dconf list /com/gexperts/TilixNext/profiles/ | xargs -I {} dconf reset -f "/com/gexperts/TilixNext/profiles/"{}

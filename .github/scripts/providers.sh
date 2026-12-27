# Native classlib dependencies from the pinned SDK. Shared by staging,
# universal assembly, signing and release verification.
providers=(rxfs rxid rx_keyaccess rxplatform)
plugins=()
archives=()
for provider in "${providers[@]}"; do
    plugins+=("providers/$provider.rxplugin")
    archives+=("forge/providers/$provider.a")
done

'use strict'

const { withInfoPlist, withAndroidManifest } = require('@expo/config-plugins')

module.exports = function withNitroContacts(config, props) {
  const permissionText =
    props?.contactsPermissionText ??
    'This app needs access to your contacts to display them.'

  // iOS: Add NSContactsUsageDescription
  config = withInfoPlist(config, (plistConfig) => {
    plistConfig.modResults.NSContactsUsageDescription = permissionText
    return plistConfig
  })

  // Android: Add READ_CONTACTS permission
  config = withAndroidManifest(config, (manifestConfig) => {
    const manifest = manifestConfig.modResults.manifest

    if (!manifest['uses-permission']) {
      manifest['uses-permission'] = []
    }

    const permissions = manifest['uses-permission']
    const readContactsPerm = 'android.permission.READ_CONTACTS'

    const alreadyHas = permissions.some(
      (p) => p?.$?.['android:name'] === readContactsPerm
    )

    if (!alreadyHas) {
      permissions.push({
        $: { 'android:name': readContactsPerm },
      })
    }

    return manifestConfig
  })

  return config
}

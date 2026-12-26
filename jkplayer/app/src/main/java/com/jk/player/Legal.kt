package com.jk.player

/**
 * Terms & Conditions and Privacy Policy text for JK Player.
 * Written to match exactly what this app's code does - see GuardedActivity, Net, Playlist,
 * MainActivity. Shown fully offline (LegalActivity just renders these strings).
 */
object Legal {
    const val LAST_UPDATED = "26 December 2026"
    const val DEVELOPER = "JK"
    const val CONTACT = "Open JK Store, go to Settings, then Help, and tap \"Report a problem\"."

    val TERMS = """
Terms & Conditions - JK Player
Last updated: $LAST_UPDATED

1. What JK Player is
JK Player is a video/IPTV player app. It plays playlists (m3u / m3u8 links, or an Xtream Codes login) that you add yourself.

2. JK Player has no channels of its own
This app does not provide, host or sell any channel, stream or video. You add only links or logins that you already have the right to watch. You are responsible for what you add and for following the law in your country.

3. Installing and updating
This app is only supported when installed and updated through JK Store. It checks this on every launch, along with whether a newer version is available, and will ask you to update or to install from JK Store if needed.

4. Network conditions
This app is built to run on mobile data with VPN turned off, and will tell you to turn off VPN, turn on mobile data, or will not run on a rooted phone. These checks happen on your device only.

5. Your playlists and logins
Everything you add (playlist names, links, EPG links, Xtream Codes host/username/password) is saved only on your own phone. See the Privacy Policy for details.

6. No warranty
JK Player is provided as-is. Streams you add may stop working for reasons outside this app's control (the link, server or your internet connection).

7. Changes
If these terms change in a way that needs your fresh consent, you will be asked again when you next open the app. Otherwise, continuing to use the app means you accept the current terms.

8. Contact
Developer: $DEVELOPER
$CONTACT
""".trimIndent()

    val PRIVACY = """
Privacy Policy - JK Player
Last updated: $LAST_UPDATED

The short version: JK Player has no sign-in, no account, and does not send your playlists to any server. Everything you add stays on your phone.

1. No account, no Google Sign-In
JK Player does not ask you to sign in, and does not use Google Sign-In or any other account system. No name, email, phone number or Google account details are collected by this app.

2. Your playlists stay on your device
When you add a playlist (name, m3u/m3u8 link, EPG link) or an Xtream Codes login (server, username, password), it is saved only in this app's private storage on your own phone (Android's app storage for JK Player). It is never uploaded to, or saved on, any server run by JK Store, JK Player or anyone else.
An Xtream Codes username and password are combined into one link so the app can fetch your channel list and play streams - this link is still only ever saved on your phone. Wherever this app shows you that field again, it is masked (shown as dots), so it is not left readable on screen.

3. What this app does send over the internet, and why
- The exact playlist link, Xtream Codes server, or stream link you entered: to fetch your channel list, TV guide (EPG) and video, directly from the server you chose. This app does not see or store what that server sends back beyond playing it.
- A one-time, read-only check of a public file listing JK Store's apps (to confirm this copy was installed from JK Store and to check whether a newer version exists). This is a plain request for a public file; it does not carry your playlists, logins or any other personal information.
No analytics, advertising or crash-reporting service is built into this app.

4. Checks this app runs on your phone
To keep the app working the way it is meant to, JK Player checks, on your device only: whether it was installed via JK Store, whether a newer version is available, whether a VPN is active, whether mobile data is on, and whether the phone appears to be rooted. None of this is sent anywhere except the one public version-check request described above.

5. Deleting your data
Because nothing is ever sent off your phone, there is nothing stored on a server to delete or wait on - clearing your data on this phone removes it immediately. To delete:
- One playlist: long-press it on the home screen and choose Delete.
- Everything at once: Android Settings > Apps > JK Player > Storage > Clear data (or uninstall the app).

6. Parental lock PIN
If you set a PIN to lock a playlist or channel, that PIN is also stored only on your phone, the same way.

7. Children
JK Player does not collect personal information from any user, so it collects none from children either. The parental lock (PIN) feature is there to help adults control what plays on a shared phone.

8. Changes to this policy
If this policy changes in a way that affects what is collected or how it is used, you will see the updated policy the next time it matters, from this same screen.

9. Contact
Developer: $DEVELOPER
$CONTACT
""".trimIndent()
}

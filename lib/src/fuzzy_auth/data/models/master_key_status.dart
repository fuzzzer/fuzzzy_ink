/// Where the master password stands on this device.
enum MasterKeyStatus {
  /// No master password yet: the first run must set one.
  notSetUp,

  /// A master password exists; the app opens with it.
  ready,

  /// The key blobs are gone from the secure storage while chats or a vault
  /// are still on the device (an Android Keystore reset, a keychain wiped by
  /// the system). Never a first run: the first run erases. The person is
  /// told, and erases only by choice.
  keysMissing,
}

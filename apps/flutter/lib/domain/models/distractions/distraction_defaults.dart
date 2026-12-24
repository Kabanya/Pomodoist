/// Domains blocked by default when website protection is first enabled.
///
/// Shared by the desktop browser bridge and the Android accessibility service
/// so both platforms start from the same starter list.
const defaultBlockedDomains = <String>[
  'youtube.com',
  'youtu.be',
  'tiktok.com',
  'instagram.com',
  'x.com',
  'twitter.com',
];

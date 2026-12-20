/// Fingerprints of every `assets/agents/<key>.md` version the app has shipped.
///
/// A stored prompt that matches one of them was never edited by the user, so it
/// may be replaced by the current asset after an app update. Edited prompts match
/// nothing and are kept. When a persona file changes, append its new fingerprint
/// (the test `every current persona is fingerprinted` prints the value).
const Map<String, Set<String>> shippedPromptFingerprints = {
  'serve': {
    '2737-3844f2c0',
    '3080-f0d9118a',
    '3150-7893673e',
    '3343-ca33eb39',
  },
  'pm': {
    '207-5b6c9975',
    '823-7b02c34a',
    '973-12e962b0',
    '1551-ac7b4f1a',
    '1958-63573ab5',
    '2063-de5bf2a4',
  },
  'food': {
    '258-1b860755',
    '832-8b9e1875',
    '982-20367b6f',
    '1472-e6eb4a73',
    '1543-8d7fde2a',
    '1950-e2fcfad3',
    '2055-e1947110',
  },
  'travel': {
    '275-6ab4002b',
    '1203-f3763166',
    '1353-927f780c',
    '2373-b0dd29d9',
    '2502-da15e871',
    '2909-640ccfb6',
    '3014-39e4810f',
  },
  'fortune': {
    '805-2a877a1d',
    '955-b91e4037',
    '1535-c79f4d18',
    '1547-30ebccbb',
    '1954-2c47ec16',
    '2059-93a44e15',
  },
  'tcas': {
    '1079-d495abcd',
    '1229-812830a7',
    '1629-e5131e9f',
    '1685-25045ec4',
    '2092-7d6d9659',
    '2197-626370d6',
    '2410-55a166a3',
  },
  'dev': {
    '199-4bb9cfc4',
    '817-f608e002',
    '967-9e3a8568',
    '1166-091b6cf9',
    '1179-0f7bddde',
    '1586-a513dee9',
    '1691-f56997c4',
  },
  'graphic': {
    '1692-011eb70a',
    '1842-b8416870',
    '1871-3b1ae6ed',
    '2278-98152030',
    '2383-1fa58d6f',
  },
  'video': {
    '946-53d123b4',
    '1096-aa6d549a',
    '2087-e343369f',
    '2218-dcd394da',
    '2523-7ab02f11',
    '2930-e7665cb8',
    '3035-5618b473',
    '3301-b0863394',
  },
  'qa': {
    '2017-f9e8583c',
    '2167-4c80cb02',
    '3283-b76e0d46',
  },
};

/// Length plus 32-bit FNV-1a of the text, ignoring line endings and outer space.
/// Only for recognising our own files; not a security hash.
String promptFingerprint(String text) {
  final units = text.replaceAll('\r\n', '\n').trim().codeUnits;
  var h = 0x811c9dc5;
  for (final u in units) {
    h = ((h ^ u) * 0x01000193) & 0xffffffff;
  }
  return '${units.length}-${h.toRadixString(16).padLeft(8, '0')}';
}

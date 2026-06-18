/// Maps the CSV's full country names to a flag emoji.
///
/// The players CSV stores full names ("Spain", "United Kingdom", "Czechia"),
/// not IOC/ISO codes — so we map name → ISO-3166 alpha-2 → regional-indicator
/// emoji. Only the ~40 countries actually present in the data need entries;
/// anything unknown falls back to a neutral white flag.
abstract final class CountryFlag {
  CountryFlag._();

  static const String _fallback = '🏳️';

  static const Map<String, String> _nameToIso = {
    'Spain': 'ES',
    'Italy': 'IT',
    'Serbia': 'RS',
    'Germany': 'DE',
    'Russia': 'RU',
    'United States': 'US',
    'United Kingdom': 'GB',
    'Great Britain': 'GB',
    'Norway': 'NO',
    'Denmark': 'DK',
    'France': 'FR',
    'Switzerland': 'CH',
    'Austria': 'AT',
    'Greece': 'GR',
    'Canada': 'CA',
    'Australia': 'AU',
    'Argentina': 'AR',
    'Czechia': 'CZ',
    'Czech Republic': 'CZ',
    'Poland': 'PL',
    'Netherlands': 'NL',
    'Belgium': 'BE',
    'Croatia': 'HR',
    'Bulgaria': 'BG',
    'Chile': 'CL',
    'Brazil': 'BR',
    'Japan': 'JP',
    'China': 'CN',
    'Finland': 'FI',
    'Hungary': 'HU',
    'Kazakhstan': 'KZ',
    'Sweden': 'SE',
    'Portugal': 'PT',
    'Slovakia': 'SK',
    'United Arab Emirates': 'AE',
  };

  /// The flag emoji for a full country name, or a neutral fallback.
  static String fromCountryName(String? country) {
    if (country == null) return _fallback;
    final iso = _nameToIso[country.trim()];
    if (iso == null) return _fallback;
    return _isoToEmoji(iso);
  }

  static String _isoToEmoji(String iso) {
    const base = 0x1F1E6; // regional indicator 'A'
    final code = iso.toUpperCase();
    final first = base + (code.codeUnitAt(0) - 0x41);
    final second = base + (code.codeUnitAt(1) - 0x41);
    return String.fromCharCode(first) + String.fromCharCode(second);
  }
}

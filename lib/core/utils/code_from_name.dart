const _accents = {
  'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a', 'ã': 'a', //
  'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e', //
  'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i', //
  'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o', 'õ': 'o', //
  'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u', //
  'ñ': 'n', 'ç': 'c', //
};

const _fallback = 'COD';

/// Código legible a partir de un nombre, con la misma regla que usa el
/// servidor (`CodeGeneratorService`) donde no lo genera él: sin tildes, en
/// mayúsculas, solo letras y números, y guiones en lugar de espacios.
String codeFromName(String name, {int maxLength = 50}) {
  final plain = name
      .toLowerCase()
      .split('')
      .map((char) => _accents[char] ?? char)
      .join()
      .toUpperCase();
  final code = plain
      .replaceAll(RegExp(r'[^A-Z0-9\s]'), '')
      .trim()
      .replaceAll(RegExp(r'\s+'), '-');
  if (code.isEmpty) return _fallback;
  return code.length > maxLength ? code.substring(0, maxLength) : code;
}

/// El código tal como lo escribió el usuario: vacío si es el que se genera a
/// partir de [name], para que siga al nombre si este cambia.
String? typedCode(String? name, String? code) =>
    name != null && code == codeFromName(name) ? null : code;

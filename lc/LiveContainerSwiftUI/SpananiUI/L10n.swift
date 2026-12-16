import Foundation

/// UI text in the iPhone's language. English text is the key and the fallback; German lives in de.lproj/Spanani.strings.
func L(_ key: String) -> String {
    NSLocalizedString(key, tableName: "Spanani", bundle: SpananiBundle.bundle, value: key, comment: "")
}

/// True when the app runs in German (iPhone language German); source data then prefers its `_de` fields.
var appIsGerman: Bool {
    SpananiBundle.bundle.preferredLocalizations.first == "de"
}

/// Same with printf-style arguments: L("%@ needs about %@.", name, size)
func L(_ key: String, _ args: CVarArg...) -> String {
    String(format: L(key), locale: Locale.current, arguments: args)
}

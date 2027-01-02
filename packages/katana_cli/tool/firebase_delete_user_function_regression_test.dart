// Project imports:
import "package:katana_cli/action/firebase/authentication.dart";

const _import = "import * as auth from \"@mathrunet/masamune_firebase_auth\";";
const _legacyImport = "import * as auth from \"@mathrunet/masamune_auth\";";
const _function = "auth.Functions.deleteUser()";

void main() {
  final imports = <String>[];
  final functions = <String>[];
  for (var i = 0; i < 2; i++) {
    _expect(
      !addDeleteUserFunction(imports, functions),
      "A new project must not be reported as using the legacy package.",
    );
    _expect(
      imports.length == 1 && imports.single == _import,
      "The import must be added exactly once from the current package.",
    );
    _expect(
      functions.length == 1 && functions.single == _function,
      "The function must be added exactly once.",
    );
  }

  final legacyImports = <String>[_legacyImport];
  final legacyFunctions = <String>[_function];
  _expect(
    addDeleteUserFunction(legacyImports, legacyFunctions),
    "The legacy package must be reported.",
  );
  _expect(
    legacyImports.length == 1 && legacyImports.single == _legacyImport,
    "The `auth` alias must not be duplicated.",
  );
  _expect(
    legacyFunctions.length == 1,
    "The existing function must not be duplicated.",
  );
}

void _expect(bool value, String message) {
  if (!value) {
    throw StateError(message);
  }
}

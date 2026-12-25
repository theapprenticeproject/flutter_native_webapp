/// The categories (`vrt`) of the course files.
const knownVerticals = {'science-lab', 'arts', 'financial-literacy', 'coding'};

/// The category of a course. shortcut: the "Coding with OctoStudio (TapApp)"
/// course has `vrt: "003"` instead of `coding`, so "003" is read as coding.
/// Remove this when the content file is fixed.
String normalizeVertical(String raw) => raw == '003' ? 'coding' : raw;

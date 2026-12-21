CREATE TABLE throws (
    id INTEGER PRIMARY KEY,
    player TEXT NOT NULL CHECK (player IN ('blue', 'orange')),
    target TEXT NOT NULL CHECK (target IN ('miss', 'outer', 'center'))
);

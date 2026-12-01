program OopPlaceTileTest;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	caseId, targetElement, targetColor, tileElement, tileColor: integer;
	tile: TTile;
	output: text;

procedure Capture(caseId, targetElement, targetColor, tileElement, tileColor: integer);
begin
	BoardCreate;
	Board.Tiles[10][10].Element := targetElement;
	Board.Tiles[10][10].Color := targetColor;
	tile.Element := tileElement;
	tile.Color := tileColor;
	OopPlaceTileProbe(10, 10, tile);
	WriteLn(output, caseId, ' ', targetElement, ' ', targetColor, ' ',
		tileElement, ' ', tileColor, ' ', Board.Tiles[10][10].Element, ' ',
		Board.Tiles[10][10].Color, ' ', Board.StatCount);
end;

begin
	VideoWriteText := QuietWrite;
	WorldCreate;
	Assign(output, 'OOPPLC.OUT');
	Rewrite(output);
	for targetColor := 0 to 255 do
		Capture(targetColor + 1, E_EMPTY, targetColor, E_DOOR, 0);

	{ Nonzero incoming choice color exercises Pascal's signed-byte wrap. }
	Capture(257, E_EMPTY, $2A, E_DOOR, 7);
	{ COLOR_CHOICE_ON_BLACK is special, but is not WHITE_ON_CHOICE. }
	Capture(258, E_EMPTY, $2A, E_SOLID, 0);
	{ Replacing the same element updates its color without damaging the tile. }
	Capture(259, E_DOOR, 0, E_DOOR, 0);
	Capture(260, E_DOOR, $2A, E_DOOR, 0);
	{ The player tile is protected and remains byte-for-byte untouched. }
	Capture(261, E_PLAYER, $2A, E_DOOR, 0);
	Close(output);
end.

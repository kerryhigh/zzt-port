program EditorElementsModeProbe;
uses Crt, Video, GameVars, Elements, Game;
var
	outputFile: text;
	writeCount, lastWriteX, lastWriteY, lastWriteColor, lastWriteChar: integer;
	captureEnabled: boolean;
{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	if not captureEnabled then Exit;
	Inc(writeCount);
	lastWriteX := x;
	lastWriteY := y;
	lastWriteColor := color;
	if Length(text) > 0 then
		lastWriteChar := Ord(text[1])
	else
		lastWriteChar := -1;
end;
{$F-}

procedure CaptureMode;
begin
	WriteLn(outputFile, 'mode ', Ord(ForceDarknessOff), ' ',
		Ord(ElementDefs[E_INVISIBLE].Character), ' ', ElementDefs[E_INVISIBLE].Color);
end;

procedure CaptureTile(x, y: integer);
var
	beforeCount: integer;
begin
	beforeCount := writeCount;
	lastWriteX := -1;
	lastWriteY := -1;
	lastWriteColor := -1;
	lastWriteChar := -1;
	BoardDrawTile(x, y);
	WriteLn(outputFile, 'draw ', writeCount - beforeCount, ' ', lastWriteX, ' ', lastWriteY, ' ',
		lastWriteColor, ' ', lastWriteChar);
end;

begin
	VideoWriteText := CaptureWrite;
	captureEnabled := false;
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	Board.Info.IsDark := true;
	World.Info.TorchTicks := 0;
	Board.Stats[0].X := 1;
	Board.Stats[0].Y := 1;
	Board.Tiles[10][10].Element := E_INVISIBLE;
	Board.Tiles[10][10].Color := $4D;
	Board.Tiles[11][10].Element := E_SOLID;
	Board.Tiles[11][10].Color := $4D;
	Assign(outputFile, 'ELMODE.OUT');
	Rewrite(outputFile);
	captureEnabled := true;
	writeCount := 0;
	CaptureMode;
	CaptureTile(10, 10);
	CaptureTile(11, 10);
	InitElementsEditor;
	CaptureMode;
	CaptureTile(10, 10);
	CaptureTile(11, 10);
	InitElementsGame;
	CaptureMode;
	CaptureTile(10, 10);
	CaptureTile(11, 10);
	Board.Info.IsDark := false;
	CaptureMode;
	CaptureTile(10, 10);
	InitElementsEditor;
	CaptureMode;
	CaptureTile(10, 10);
	InitElementsGame;
	CaptureMode;
	CaptureTile(10, 10);
	Close(outputFile);
	Dispose(IoTmpBuf);
end.

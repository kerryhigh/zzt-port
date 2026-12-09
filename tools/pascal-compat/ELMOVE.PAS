program ElementMoveProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game;
const
	WriteCapacity = 4;
var
	output: text;
	i, x, caseId: integer;
	writeCount: integer;
	writeX, writeY, writeColor, writeCharacter: array[1..WriteCapacity] of integer;
	captureWrites: boolean;

{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	writeCount := writeCount + 1;
	if captureWrites and (writeCount <= WriteCapacity) then begin
		writeX[writeCount] := x;
		writeY[writeCount] := y;
		writeColor[writeCount] := color;
		if Length(text) > 0 then
			writeCharacter[writeCount] := Ord(text[1])
		else
			writeCharacter[writeCount] := -1;
	end;
end;
{$F-}

procedure ResetCase(hasStat: boolean);
begin
	BoardCreate;
	FillChar(Board.Stats, SizeOf(Board.Stats), 0);
	for i := 0 to MAX_STAT + 1 do begin
		Board.Stats[i].Follower := -1;
		Board.Stats[i].Leader := -1;
	end;
	Board.StatCount := 0;
	Board.Stats[0].X := 10;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $70;
	Board.Stats[1].X := 255;
	Board.Stats[1].Y := 255;
	Board.Tiles[10][10].Element := E_PLAYER;
	Board.Tiles[10][10].Color := ElementDefs[E_PLAYER].Color;
	Board.Tiles[11][10].Element := E_BOULDER;
	Board.Tiles[11][10].Color := $2E;
	Board.Tiles[12][10].Element := E_EMPTY;
	Board.Tiles[12][10].Color := $37;
	Board.Tiles[13][10].Element := E_EMPTY;
	Board.Tiles[13][10].Color := $19;
	Board.Info.IsDark := false;
	World.Info.TorchTicks := 0;
	ForceDarknessOff := true;
	if hasStat then begin
		Board.StatCount := 1;
		Board.Stats[1] := StatTemplateDefault;
		Board.Stats[1].X := 11;
		Board.Stats[1].Y := 10;
		Board.Stats[1].Under.Element := E_EMPTY;
		Board.Stats[1].Under.Color := $70;
		Board.Tiles[11][10].Element := E_OBJECT;
	end;
	writeCount := 0;
end;

procedure PrintCase(caseId: integer; hasStat: boolean);
var
	j: integer;
begin
	Write(output, 'element-move ', caseId, ' ', Ord(hasStat), ' ', Board.StatCount,
		' ', Board.Stats[0].X, ' ', Board.Stats[0].Y,
		' ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' ', Board.Stats[1].Under.Element, ' ', Board.Stats[1].Under.Color);
	for x := 10 to 13 do
		Write(output, ' ', Board.Tiles[x][10].Element, ' ', Board.Tiles[x][10].Color);
	Write(output, ' ', writeCount);
	for j := 1 to WriteCapacity do begin
		if j <= writeCount then
			Write(output, ' ', writeX[j], ' ', writeY[j], ' ', writeColor[j], ' ', writeCharacter[j])
		else
			Write(output, ' -1 -1 -1 -1');
	end;
	WriteLn(output);
	Flush(output);
end;

begin
	VideoWriteText := CaptureWrite;
	New(IoTmpBuf);
	WorldCreate;
	Assign(output, 'ELMOVE.OUT');
	Rewrite(output);
	for caseId := 1 to 2 do begin
		ResetCase(caseId = 1);
		captureWrites := true;
		ElementMove(11, 10, 12, 10);
		captureWrites := false;
		PrintCase(caseId, caseId = 1);
	end;
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.

program PushableTouchProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game;
var
	output: text;
	i: integer;
	deltaX, deltaY: integer;
	videoWriteCount: integer;
	videoWriteX: array[1..4] of integer;
	videoWriteY: array[1..4] of integer;
	videoWriteColor: array[1..4] of integer;
	videoWriteCharacter: array[1..4] of integer;

{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	videoWriteCount := videoWriteCount + 1;
	if videoWriteCount <= 4 then begin
		videoWriteX[videoWriteCount] := x;
		videoWriteY[videoWriteCount] := y;
		videoWriteColor[videoWriteCount] := color;
		if Length(text) > 0 then
			videoWriteCharacter[videoWriteCount] := Ord(text[1])
		else
			videoWriteCharacter[videoWriteCount] := -1;
	end;
end;
{$F-}

function SoundByte(index: integer): integer;
begin
	if index <= Length(SoundBuffer) then
		SoundByte := Ord(SoundBuffer[index])
	else
		SoundByte := -1;
end;

procedure ResetCase(blocked: boolean; recursive: boolean);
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
	Board.Stats[1].X := 255;
	Board.Stats[1].Y := 255;
	Board.Tiles[10][10].Element := E_PLAYER;
	Board.Tiles[10][10].Color := ElementDefs[E_PLAYER].Color;
	Board.Tiles[11][10].Element := E_BOULDER;
	Board.Tiles[11][10].Color := $0E;
	Board.Tiles[12][10].Element := E_EMPTY;
	Board.Tiles[12][10].Color := $70;
	Board.Tiles[13][10].Element := E_EMPTY;
	Board.Tiles[13][10].Color := $70;
	Board.Tiles[15][10].Element := E_BOARD_EDGE;
	Board.Tiles[11][11].Element := E_EMPTY;
	Board.Tiles[11][11].Color := $70;
	if blocked then begin
		Board.Tiles[12][10].Element := E_SOLID;
		Board.Tiles[12][10].Color := $0F;
	end else if recursive then begin
		Board.Tiles[12][10].Element := E_BOULDER;
		Board.Tiles[12][10].Color := $0E;
	end;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBlockQueueing := false;
	SoundBuffer := '';
	videoWriteCount := 0;
	VideoWriteText := CaptureWrite;
	World.Info.Health := 100;
end;

procedure PrintCase(caseId: integer);
var
	x, j: integer;
begin
	Write(output, 'push-touch ', caseId, ' ', deltaX, ' ', deltaY,
		' ', Board.Stats[0].X, ' ', Board.Stats[0].Y,
		' ', World.Info.Health);
	for x := 10 to 14 do
		Write(output, ' ', Board.Tiles[x][10].Element, ' ', Board.Tiles[x][10].Color);
	Write(output, ' ', Board.Tiles[11][11].Element, ' ', Board.Tiles[11][11].Color);
	Write(output, ' ', Board.StatCount, ' ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY);
	Write(output, ' ', Board.Stats[2].X, ' ', Board.Stats[2].Y,
		' ', Board.Stats[2].StepX, ' ', Board.Stats[2].StepY);
	Write(output, ' ', SoundCurrentPriority, ' ', Ord(SoundIsPlaying),
		' ', Length(SoundBuffer));
	for j := 1 to 16 do
		Write(output, ' ', SoundByte(j));
	Write(output, ' ', videoWriteCount);
	for j := 1 to 4 do begin
		if j <= videoWriteCount then
			Write(output, ' ', videoWriteX[j], ' ', videoWriteY[j],
				' ', videoWriteColor[j], ' ', videoWriteCharacter[j])
		else
			Write(output, ' -1 -1 -1 -1');
	end;
	WriteLn(output);
	Flush(output);
end;

procedure RunTransporterCase(caseId, initialDirection: integer;
	hasNextTransporter: boolean; nextDirection: integer; blockedExit: boolean);
begin
	ResetCase(false, false);
	Board.StatCount := 1;
	Board.Stats[1] := StatTemplateDefault;
	Board.Stats[1].X := 12;
	Board.Stats[1].Y := 10;
	Board.Stats[1].StepX := initialDirection;
	Board.Stats[1].StepY := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := 0;
	Board.Tiles[12][10].Element := E_TRANSPORTER;
	Board.Tiles[12][10].Color := $2A;
	if hasNextTransporter then begin
		Board.StatCount := 2;
		Board.Stats[2] := StatTemplateDefault;
		Board.Stats[2].X := 13;
		Board.Stats[2].Y := 10;
		Board.Stats[2].StepX := nextDirection;
		Board.Stats[2].StepY := 0;
		Board.Stats[2].Under.Element := E_EMPTY;
		Board.Stats[2].Under.Color := 0;
		Board.Tiles[13][10].Element := E_TRANSPORTER;
		Board.Tiles[13][10].Color := $2A;
	end else if blockedExit then begin
		Board.Tiles[13][10].Element := E_SOLID;
		Board.Tiles[13][10].Color := $0F;
	end;
	deltaX := 1;
	deltaY := 0;
	ElementDefs[E_BOULDER].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintCase(caseId);
end;

procedure RunSliderCase(caseId: integer; element: integer; pushDeltaX, pushDeltaY: integer);
begin
	ResetCase(false, false);
	Board.Tiles[11][10].Element := element;
	Board.Tiles[11][10].Color := $0F;
	deltaX := pushDeltaX;
	deltaY := pushDeltaY;
	ElementDefs[element].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintCase(caseId);
end;

begin
	VideoWriteText := CaptureWrite;
	New(IoTmpBuf);
	WorldCreate;
	Assign(output, 'PUSHTCH.OUT');
	Rewrite(output);

	ResetCase(false, false);
	deltaX := 1;
	deltaY := 0;
	ElementDefs[E_BOULDER].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintCase(1);

	ResetCase(true, false);
	deltaX := 1;
	deltaY := 0;
	ElementDefs[E_BOULDER].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintCase(2);

	ResetCase(false, true);
	deltaX := 1;
	deltaY := 0;
	ElementDefs[E_BOULDER].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintCase(3);

	RunSliderCase(4, E_SLIDER_NS, 1, 0);
	RunSliderCase(5, E_SLIDER_NS, 0, 1);
	RunSliderCase(6, E_SLIDER_EW, 0, 1);
	RunSliderCase(7, E_SLIDER_EW, 1, 0);
	RunTransporterCase(8, 1, false, 0, false);
	RunTransporterCase(9, -1, false, 0, false);
	RunTransporterCase(10, 1, true, -1, false);
	RunTransporterCase(11, 1, true, 1, false);
	RunTransporterCase(12, 1, false, 0, true);

	ResetCase(false, false);
	Board.StatCount := 1;
	Board.Stats[1] := StatTemplateDefault;
	Board.Stats[1].X := 12;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[12][10].Element := E_BULLET;
	Board.Tiles[12][10].Color := ElementDefs[E_BULLET].Color;
	deltaX := 1;
	deltaY := 0;
	ElementDefs[E_BOULDER].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintCase(13);

	ResetCase(false, false);
	Board.Stats[0].X := 12;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $70;
	Board.Tiles[10][10].Element := E_EMPTY;
	Board.Tiles[10][10].Color := $70;
	Board.Tiles[12][10].Element := E_PLAYER;
	Board.Tiles[12][10].Color := ElementDefs[E_PLAYER].Color;
	Board.Tiles[13][10].Element := E_SOLID;
	Board.Tiles[13][10].Color := $0F;
	deltaX := 1;
	deltaY := 0;
	ElementDefs[E_BOULDER].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintCase(14);

	ResetCase(false, false);
	Board.Tiles[12][10].Element := E_WATER;
	Board.Tiles[12][10].Color := ElementDefs[E_WATER].Color;
	deltaX := 1;
	deltaY := 0;
	ElementDefs[E_BOULDER].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintCase(15);

	ResetCase(false, false);
	Board.Tiles[12][10].Element := E_BREAKABLE;
	Board.Tiles[12][10].Color := ElementDefs[E_BREAKABLE].Color;
	deltaX := 1;
	deltaY := 0;
	ElementDefs[E_BOULDER].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintCase(16);

	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.

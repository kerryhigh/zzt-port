program DamageProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game;
var
	captureCell: boolean;
	captureDamageCell: boolean;
	capturedCellCount: integer;
	capturedCellX, capturedCellY, capturedCellColor, capturedCellCharacter: array[1..2] of byte;
	damageCellCount: integer;
	damageCellOverflow: boolean;
	damageCellX, damageCellY, damageCellColor, damageCellCharacter: array[1..2] of byte;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
	if captureDamageCell and (x = 29) and (y = 11) then begin
		damageCellCount := damageCellCount + 1;
		if damageCellCount <= 2 then begin
			damageCellX[damageCellCount] := x;
			damageCellY[damageCellCount] := y;
			damageCellColor[damageCellCount] := color;
			if Length(text) > 0 then
				damageCellCharacter[damageCellCount] := Ord(text[1])
			else
				damageCellCharacter[damageCellCount] := 0;
		end else
			damageCellOverflow := true;
	end;
	if captureCell and (x = 10) and (y = 9) then begin
		capturedCellCount := capturedCellCount + 1;
		if capturedCellCount <= 2 then begin
			capturedCellX[capturedCellCount] := x;
			capturedCellY[capturedCellCount] := y;
			capturedCellColor[capturedCellCount] := color;
			if Length(text) > 0 then
				capturedCellCharacter[capturedCellCount] := Ord(text[1])
			else
				capturedCellCharacter[capturedCellCount] := 0;
		end;
	end;
end;
{$F-}
var
	output: text;
	cellOutput: text;
	deltaX, deltaY: integer;

procedure ResetScene;
begin
	WorldCreate;
	BoardCreate;
	GameStateElement := E_PLAYER;
	DebugEnabled := false;
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Tiles[30][12].Element := E_PLAYER;
	Board.Tiles[30][12].Color := $1F;
	deltaX := 2;
	deltaY := -1;
end;

procedure PrintState(name: string);
var
	i: integer;
begin
	Write(output, name, ' health ', World.Info.Health, ' player ', Board.Tiles[30][12].Element, ' ', Board.Tiles[30][12].Color,
		' tile ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' message "', Board.Info.Message, '" stats ', Board.StatCount);
	if Board.StatCount > 0 then
		Write(output, ' ', Board.Stats[1].P2);
	Write(output, ' sound ', SoundCurrentPriority, ' ', Length(SoundBuffer));
	for i := 1 to Length(SoundBuffer) do
		Write(output, ' ', Ord(SoundBuffer[i]));
	WriteLn(output, ' delta ', deltaX, ' ', deltaY);
	Flush(output);
end;

procedure PrintSlimeTouchCell;
var
	i: integer;
begin
	Write(output, 'slime-touch-cell ', capturedCellCount);
	for i := 1 to 2 do
		Write(output, ' ', capturedCellX[i], ' ', capturedCellY[i], ' ',
			capturedCellColor[i], ' ', capturedCellCharacter[i]);
	WriteLn(output);
end;

procedure PrintDamageReenterCell(var stream: text);
var
	i: integer;
begin
	Write(stream, 'damage-reenter-cell ', damageCellCount, ' ', Ord(damageCellOverflow));
	for i := 1 to 2 do
		Write(stream, ' ', damageCellX[i], ' ', damageCellY[i], ' ',
			damageCellColor[i], ' ', damageCellCharacter[i]);
	WriteLn(stream);
	Flush(stream);
end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	TickTimeDuration := 4;
	New(IoTmpBuf);
	Assign(output, 'DAMAGE.OUT');
	Rewrite(output);
	Assign(cellOutput, 'DAMAGEC.OUT');
	Rewrite(cellOutput);

	ResetScene;
	World.Info.Health := 15;
	Board.Info.ReenterWhenZapped := false;
	DamageStat(0);
	PrintState('damage-nonlethal');

	ResetScene;
	World.Info.Health := 5;
	Board.Info.ReenterWhenZapped := false;
	DamageStat(0);
	PrintState('damage-lethal');

	ResetScene;
	World.Info.Health := 15;
	Board.Info.ReenterWhenZapped := true;
	Board.Info.StartPlayerX := 50;
	Board.Info.StartPlayerY := 25;
	damageCellCount := 0;
	damageCellOverflow := false;
	captureDamageCell := true;
	DamageStat(0);
	captureDamageCell := false;
	if (damageCellCount <> 2) or damageCellOverflow then Halt(91);
	PrintState('damage-reenter');
	PrintDamageReenterCell(cellOutput);

	ResetScene;
	Board.StatCount := 1;
	Board.Stats[1] := StatTemplateDefault;
	Board.Stats[1].X := 11;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[11][10].Element := E_BULLET;
	Board.Tiles[11][10].Color := ElementDefs[E_BULLET].Color;
	DamageStat(1);
	PrintState('damage-stat-bullet');

	ResetScene;
	Board.StatCount := 1;
	Board.Stats[1] := StatTemplateDefault;
	Board.Stats[1].X := 11;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[11][10].Element := E_OBJECT;
	Board.Tiles[11][10].Color := $2A;
	DamageStat(1);
	PrintState('damage-stat-object');

	ResetScene;
	Board.StatCount := 1;
	Board.Stats[1] := StatTemplateDefault;
	Board.Stats[1].X := 11;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[11][10].Element := E_SLIME;
	Board.Tiles[11][10].Color := ElementDefs[E_SLIME].Color;
	DamageStat(1);
	PrintState('damage-stat-other');

	ResetScene;
	Board.StatCount := 1;
	Board.Stats[1].X := 11;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[11][10].Element := E_SLIME;
	Board.Tiles[11][10].Color := $3A;
	capturedCellCount := 0;
	captureCell := true;
	ElementDefs[E_SLIME].TouchProc(11, 10, 0, deltaX, deltaY);
	captureCell := false;
	if capturedCellCount <> 2 then Halt(90);
	PrintState('slime-touch');
	PrintSlimeTouchCell;

	ResetScene;
	Board.StatCount := 1;
	Board.Stats[1].X := 11;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[11][10].Element := E_BEAR;
	Board.Tiles[11][10].Color := ElementDefs[E_BEAR].Color;
	ElementDefs[E_BEAR].TouchProc(11, 10, 0, deltaX, deltaY);
	PrintState('damaging-touch');

	Close(output);
	Close(cellOutput);
	Dispose(IoTmpBuf);
end.

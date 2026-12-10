program EnergizerTouchProbe;
uses Crt, Video, GameVars, Elements, Sounds, Oop, Game;
var
	output: text;
	debugOutput: text;
	captureCell: boolean;
	captureCase: integer;
	captureScreenX: byte;
	capturedCellCount: array[0..2] of integer;
	capturedCellX, capturedCellY, capturedCellColor, capturedCellCharacter: array[0..2] of byte;
	quietX, quietY: integer;
	deltaX, deltaY: integer;
	repeatDeltaX, repeatDeltaY: integer;
	broadcastDeltaX, broadcastDeltaY: integer;
	i: integer;
	objectScript: string[255];
	broadcastScriptOne, broadcastScriptTwo: string[255];
	broadcastScriptLocked, broadcastScriptOther: string[255];

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
	if captureCell and (x = captureScreenX) and (y = 9) then begin
		capturedCellCount[captureCase] := capturedCellCount[captureCase] + 1;
		if capturedCellCount[captureCase] = 1 then begin
			capturedCellX[captureCase] := x;
			capturedCellY[captureCase] := y;
			capturedCellColor[captureCase] := color;
			if Length(text) > 0 then
				capturedCellCharacter[captureCase] := Ord(text[1])
			else
				capturedCellCharacter[captureCase] := 0;
		end;
	end;
end;
{$F-}

procedure Mark(stage: string);
begin
	Assign(debugOutput, 'ENERGYDBG.OUT');
	Rewrite(debugOutput);
	WriteLn(debugOutput, stage);
	Close(debugOutput);
end;

procedure WriteCellOutput(caseName: string; caseIndex: integer);
begin
	WriteLn(output, caseName, ' ', capturedCellCount[caseIndex], ' ',
		capturedCellX[caseIndex], ' ', capturedCellY[caseIndex], ' ',
		capturedCellColor[caseIndex], ' ', capturedCellCharacter[caseIndex]);
end;

begin
	VideoWriteText := QuietWrite;
	captureCell := false;
	TickSpeed := 4;
	TickTimeDuration := 8;
	New(IoTmpBuf);
	Assign(output, 'ENERGY.OUT');
	Rewrite(output);
	Mark('before-world');
	WorldCreate;
	Mark('after-world');
	GameStateElement := E_PLAYER;
	DebugEnabled := false;
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
	Mark('after-init');
	WriteLn(output, 'energizer-state');
	Flush(output);

	{ A player-origin touch broadcasts ALL:ENERGIZE to every unlocked matching stat. }
	broadcastScriptOne := '@ONE'#13':ENERGIZE'#13'#CYCLE 5'#13;
	broadcastScriptTwo := '@TWO'#13':ENERGIZE'#13'#CYCLE 3'#13;
	broadcastScriptLocked := '@LOCKED'#13':ENERGIZE'#13;
	broadcastScriptOther := '@OTHER'#13':TOUCH'#13;
	Board.StatCount := 4;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].P2 := 0;
	Board.Stats[1].Data := Ptr(Seg(broadcastScriptOne), Ofs(broadcastScriptOne) + 1);
	Board.Stats[1].DataPos := 41;
	Board.Stats[1].DataLen := Length(broadcastScriptOne);
	Board.Stats[2].X := 20;
	Board.Stats[2].Y := 10;
	Board.Stats[2].P2 := 0;
	Board.Stats[2].Data := Ptr(Seg(broadcastScriptTwo), Ofs(broadcastScriptTwo) + 1);
	Board.Stats[2].DataPos := 52;
	Board.Stats[2].DataLen := Length(broadcastScriptTwo);
	Board.Stats[3].X := 30;
	Board.Stats[3].Y := 10;
	Board.Stats[3].P2 := 1;
	Board.Stats[3].Data := Ptr(Seg(broadcastScriptLocked), Ofs(broadcastScriptLocked) + 1);
	Board.Stats[3].DataPos := 63;
	Board.Stats[3].DataLen := Length(broadcastScriptLocked);
	Board.Stats[4].X := 40;
	Board.Stats[4].Y := 10;
	Board.Stats[4].P2 := 0;
	Board.Stats[4].Data := Ptr(Seg(broadcastScriptOther), Ofs(broadcastScriptOther) + 1);
	Board.Stats[4].DataPos := 74;
	Board.Stats[4].DataLen := Length(broadcastScriptOther);
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[20][10].Element := E_OBJECT;
	Board.Tiles[30][10].Element := E_OBJECT;
	Board.Tiles[40][10].Element := E_OBJECT;
	Board.Tiles[11][10].Element := E_ENERGIZER;
	Board.Tiles[11][10].Color := $3F;
	World.Info.EnergizerTicks := 1;
	MessageEnergizerNotShown := false;
	FillChar(Board.Info.Message, SizeOf(Board.Info.Message), 0);
	Board.Info.Message := 'KEEP';
	broadcastDeltaX := 2;
	broadcastDeltaY := 1;
	captureCase := 0;
	captureScreenX := 10;
	capturedCellCount[captureCase] := 0;
	captureCell := true;
	ElementDefs[E_ENERGIZER].TouchProc(11, 10, 0, broadcastDeltaX, broadcastDeltaY);
	captureCell := false;
	WriteLn(output, 'energizer-broadcast ',
		Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color, ' ',
		World.Info.EnergizerTicks, ' ', SoundCurrentPriority, ' ', Length(SoundBuffer), ' ',
		Ord(SoundBuffer[1]), ' ', Ord(SoundBuffer[2]), ' ',
		Ord(SoundBuffer[Length(SoundBuffer)-1]), ' ', Ord(SoundBuffer[Length(SoundBuffer)]), ' ',
		Length(Board.Info.Message), ' ', Ord(MessageEnergizerNotShown), ' ', Board.StatCount, ' ',
		Board.Stats[1].P2, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[2].P2, ' ', Board.Stats[2].DataPos, ' ',
		Board.Stats[3].P2, ' ', Board.Stats[3].DataPos, ' ',
		Board.Stats[4].P2, ' ', Board.Stats[4].DataPos, ' ',
		broadcastDeltaX, ' ', broadcastDeltaY);
	WriteCellOutput('energizer-broadcast-cell', 0);
	Write(output, 'energizer-broadcast-message');
	for i := 1 to 30 do Write(output, ' ', Ord(Board.Info.Message[i]));
	WriteLn(output);
	Write(output, 'energizer-broadcast-sound');
	for i := 1 to Length(SoundBuffer) do Write(output, ' ', Ord(SoundBuffer[i]));
	WriteLn(output);

	Board.StatCount := 1;
	for i := 1 to 4 do
		FillChar(Board.Stats[i], SizeOf(Board.Stats[i]), 0);
	FillChar(Board.Info.Message, SizeOf(Board.Info.Message), 0);
	SoundBuffer := '';
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBlockQueueing := false;

	objectScript := '@TARGET'#13':ENERGIZE'#13'#CYCLE 5'#13;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].P2 := 0;
	Board.Stats[1].Data := Ptr(Seg(objectScript), Ofs(objectScript) + 1);
	Board.Stats[1].DataPos := 0;
	Board.Stats[1].DataLen := Length(objectScript);
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[11][10].Element := E_ENERGIZER;
	Board.Tiles[11][10].Color := $3F;
	World.Info.EnergizerTicks := 0;
	MessageEnergizerNotShown := true;
	deltaX := 3;
	deltaY := -2;
	quietX := 0;
	quietY := 0;
	Mark('before-touch');
	captureCase := 1;
	captureScreenX := 10;
	capturedCellCount[captureCase] := 0;
	captureCell := true;
	ElementDefs[E_ENERGIZER].TouchProc(11, 10, 0, deltaX, deltaY);
	captureCell := false;
	Mark('after-touch');

	Mark('before-output');
	WriteLn(output, 'energizer ',
		Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color, ' ',
		World.Info.EnergizerTicks, ' ', SoundCurrentPriority, ' ', Length(SoundBuffer), ' ',
		Ord(SoundBuffer[1]), ' ', Ord(SoundBuffer[2]), ' ',
		Ord(SoundBuffer[Length(SoundBuffer)-1]), ' ', Ord(SoundBuffer[Length(SoundBuffer)]), ' ',
		Length(Board.Info.Message), ' ', Ord(MessageEnergizerNotShown), ' ', Board.StatCount, ' ',
		Board.Stats[2].X, ' ', Board.Stats[2].Y, ' ', Board.Stats[2].P2, ' ', Board.Stats[1].DataPos, ' ',
	deltaX, ' ', deltaY);
	WriteCellOutput('energizer-cell', 1);
	Write(output, 'energizer-message');
	for i := 1 to Length(Board.Info.Message) do Write(output, ' ', Ord(Board.Info.Message[i]));
	WriteLn(output);
	Write(output, 'energizer-sound');
	for i := 1 to Length(SoundBuffer) do Write(output, ' ', Ord(SoundBuffer[i]));
	WriteLn(output);

	Board.Tiles[12][10].Element := E_ENERGIZER;
	Board.Tiles[12][10].Color := $2F;
	repeatDeltaX := -4;
	repeatDeltaY := 7;
	captureCase := 2;
	captureScreenX := 11;
	capturedCellCount[captureCase] := 0;
	captureCell := true;
	ElementDefs[E_ENERGIZER].TouchProc(12, 10, 0, repeatDeltaX, repeatDeltaY);
	captureCell := false;
	WriteLn(output, 'energizer-repeat ',
		Board.Tiles[12][10].Element, ' ', Board.Tiles[12][10].Color, ' ',
		World.Info.EnergizerTicks, ' ', SoundCurrentPriority, ' ', Length(SoundBuffer), ' ',
		Ord(SoundBuffer[1]), ' ', Ord(SoundBuffer[2]), ' ',
		Ord(SoundBuffer[Length(SoundBuffer)-1]), ' ', Ord(SoundBuffer[Length(SoundBuffer)]), ' ',
		Length(Board.Info.Message), ' ', Ord(MessageEnergizerNotShown), ' ', Board.StatCount, ' ',
		Board.Stats[2].X, ' ', Board.Stats[2].Y, ' ', Board.Stats[2].P2, ' ', Board.Stats[1].DataPos, ' ',
		repeatDeltaX, ' ', repeatDeltaY);
	WriteCellOutput('energizer-repeat-cell', 2);
	Write(output, 'energizer-repeat-message');
	for i := 1 to Length(Board.Info.Message) do Write(output, ' ', Ord(Board.Info.Message[i]));
	WriteLn(output);
	Write(output, 'energizer-repeat-sound');
	for i := 1 to Length(SoundBuffer) do Write(output, ' ', Ord(SoundBuffer[i]));
	WriteLn(output);
	Close(output);
	Dispose(IoTmpBuf);
end.

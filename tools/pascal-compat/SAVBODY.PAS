{$M 49152,163840,655360}
program SAVBODY;
uses Crt, Video, GameVars, Game, Input;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	loaded: boolean;
	fileBase, captureName: string[8];
	caseId, code, ix, iy: integer;
	fileExtension: string[4];
	outputBase: string[8];
begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	RandSeed := 0;

	if (ParamCount > 0) and (ParamStr(1) = 'G') then begin
		fileExtension := '.SAV';
		if ParamCount > 1 then fileExtension := ParamStr(2);
		if (fileExtension <> '.SAV') and (fileExtension <> '.ZZT') then Halt(6);
		WorldCreate;
		if not WorldLoad('DEMO', '.ZZT', false) then Halt(1);
		outputBase := 'HDSAVE';
		if fileExtension = '.ZZT' then outputBase := 'HDWORLD'
		else World.Info.IsSave := true;
		WorldSave(outputBase, fileExtension);
		Halt(0);
	end;

	if ParamCount < 2 then Halt(2);
	fileExtension := '.SAV';
	if ParamCount > 2 then fileExtension := ParamStr(3);
	if (fileExtension <> '.SAV') and (fileExtension <> '.ZZT') then Halt(6);
	fileBase := ParamStr(1);
	if (Length(fileBase) <> 6) or (fileBase[1] <> 'P') then Halt(3);
	Val(Copy(fileBase, 2, 5), caseId, code);
	if code <> 0 then Halt(4);
	if ParamStr(2) = 'A' then
		captureName := 'CAPA.OUT'
	else if ParamStr(2) = 'B' then
		captureName := 'CAPB.OUT'
	else
		Halt(5);

	WorldCreate;
	{ BoardCreate intentionally leaves these Stat[0] fields untouched. Seed
	  that source-uninitialized pre-load state to match the production harness's
	  zeroed allocation without changing the WorldLoad implementation. }
	Board.Stats[0].StepX := 0;
	Board.Stats[0].StepY := 0;
	Board.Stats[0].P1 := 0;
	Board.Stats[0].P2 := 0;
	Board.Stats[0].P3 := 0;
	Board.Stats[0].Follower := 0;
	Board.Stats[0].Leader := 0;
	Board.Stats[0].DataPos := 0;
	World.Info.Ammo := 8;
	World.Info.Gems := 4;
	World.Info.Health := 37;
	World.Info.Torches := 2;
	World.Info.TorchTicks := 123;
	World.Info.EnergizerTicks := 43;
	World.Info.Score := 777;
	World.Info.BoardTimeSec := 17;
	World.Info.BoardTimeHsec := 23;
	World.Info.IsSave := true;
	World.Info.Keys[1] := true;
	World.Info.Keys[3] := true;
	World.Info.Keys[7] := true;
	World.Info.Name := 'PRELOAD';
	InputKeyPressed := #0;
	loaded := WorldLoad(fileBase, fileExtension, false);

	Assign(output, captureName);
	Append(output);
	Write(output, caseId, ' ', Ord(loaded), ' ', World.BoardCount, ' ',
		World.BoardLen[0], ' ', ReturnBoardId, ' ', World.Info.CurrentBoard,
		' ', World.Info.Ammo, ' ', World.Info.Gems, ' ', World.Info.Health,
		' ', World.Info.Torches, ' ', World.Info.TorchTicks, ' ',
		World.Info.EnergizerTicks, ' ', World.Info.Score, ' ',
		World.Info.BoardTimeSec, ' ', World.Info.BoardTimeHsec, ' ',
		Ord(World.Info.IsSave), ' ', Board.StatCount, ' ', Ord(InputKeyPressed),
		' ', Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ',
		Board.Stats[0].StepX, ' ', Board.Stats[0].StepY, ' ',
		Board.Stats[0].Cycle, ' ', Board.Stats[0].P1, ' ',
		Board.Stats[0].P2, ' ', Board.Stats[0].P3, ' ',
		Board.Stats[0].Follower, ' ', Board.Stats[0].Leader, ' ',
		Board.Stats[0].Under.Element, ' ', Board.Stats[0].Under.Color, ' ',
		Board.Stats[0].DataPos, ' ', Board.Stats[0].DataLen, ' ');
	for ix := 1 to 7 do Write(output, Ord(World.Info.Keys[ix]), ' ');
	for ix := 0 to BOARD_WIDTH + 1 do
		for iy := 0 to BOARD_HEIGHT + 1 do
			Write(output, Board.Tiles[ix][iy].Element, ' ',
				Board.Tiles[ix][iy].Color, ' ');
	WriteLn(output);
	Close(output);
	{ The loader state is fully captured. This standalone probe does not enter
	  the game loop; halt here so malformed input cannot strand batch cleanup. }
	Halt(0);
end.

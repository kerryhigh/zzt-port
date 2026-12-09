program EditorAskSaveChangedProbe;
uses Crt, Video, GameVars, Game, Editor, Elements, Input, Sounds;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	saveOutput: text;
	playerTickOutput: text;
	keyboardOutput: text;
	cycleOutput: text;
	snapshotOutput: text;
	mode, i, fileNameLength: integer;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	{ Match production's defined zeroed startup state before source initialization. }
	FillChar(World, SizeOf(World), 0);
	FillChar(Board, SizeOf(Board), 0);
	RandSeed := 0;
	GenerateTransitionTable;
	Assign(snapshotOutput, 'EDSTSTA.OUT');
	Rewrite(snapshotOutput);
	Close(snapshotOutput);
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	{ Keep the noncurrent board record and unused WorldInfo bytes defined. }
	World.BoardLen[1] := 0;
	World.BoardData[1] := nil;
	World.Info.unk1 := 0;
	Assign(output, 'EDSAVE.OUT');
	Rewrite(output);
	{ Exercise the accepted save prompt with both a real name and an empty name. }
	for mode := 0 to 5 do begin
		EditorSaveProbeMode := mode;
		EditorSaveProbePromptCalls := 0;
		EditorSaveProbeSaveCalls := 0;
		EditorSaveProbeWorldSaveCalls := 0;
		World.Info.Name := 'ABCDEFGHIJKLMNOPQRST';
		LoadedGameFileName := 'ORIGINAL';
		EditorLoop;
		fileNameLength := Length(LoadedGameFileName);
		Write(output, mode, ' ', EditorSaveProbePromptCalls, ' ',
			EditorSaveProbeSaveCalls, ' ', EditorSaveProbeWorldSaveCalls,
			' ', Length(World.Info.Name));
		for i := 1 to 20 do
			Write(output, ' ', Ord(World.Info.Name[i]));
		Write(output, ' ', fileNameLength);
		for i := 1 to 8 do begin
			if i <= fileNameLength then
				Write(output, ' ', Ord(LoadedGameFileName[i]))
			else
				Write(output, ' 0');
		end;
		WriteLn(output);
	end;
	Close(output);

	{ Exercise the accepted in-game save path. The staged SidebarPromptString
	  hook supplies only the deterministic filename; GameWorldSave and
	  WorldSave remain the reconstructed Pascal implementations. }
	WorldUnload;
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	World.BoardLen[1] := 0;
	World.BoardData[1] := nil;
	World.Info.unk1 := 0;
	World.Info.Name := 'ORIGINAL';
	World.Info.IsSave := true;
	SavedGameFileName := 'OLDNAME';
	EditorSaveProbeMode := 2;
	EditorSaveProbeSaveCalls := 0;
	EditorSaveProbeWorldSaveCalls := 0;
	Assign(saveOutput, 'SAVEGAME.OUT');
	Rewrite(saveOutput);
	GameWorldSave('Save game:', SavedGameFileName, '.SAV');
	WriteLn(saveOutput, 'ACCEPT ', SavedGameFileName, ' ', World.Info.Name, ' ',
		Ord(World.Info.IsSave), ' ', EditorSaveProbeSaveCalls, ' ',
		EditorSaveProbeWorldSaveCalls);

	{ An accepted but empty name and Escape both leave the existing save name
	  untouched and must not enter WorldSave. }
	SavedGameFileName := 'EMPTY';
	EditorSaveProbeMode := 5;
	EditorSaveProbeSaveCalls := 0;
	EditorSaveProbeWorldSaveCalls := 0;
	GameWorldSave('Save game:', SavedGameFileName, '.SAV');
	WriteLn(saveOutput, 'EMPTY ', SavedGameFileName, ' ', World.Info.Name, ' ',
		Ord(World.Info.IsSave), ' ', EditorSaveProbeSaveCalls, ' ',
		EditorSaveProbeWorldSaveCalls);

	SavedGameFileName := 'CANCEL';
	EditorSaveProbeMode := 0;
	EditorSaveProbeSaveCalls := 0;
	EditorSaveProbeWorldSaveCalls := 0;
	GameWorldSave('Save game:', SavedGameFileName, '.SAV');
	WriteLn(saveOutput, 'ESCAPE ', SavedGameFileName, ' ', World.Info.Name, ' ',
		Ord(World.Info.IsSave), ' ', EditorSaveProbeSaveCalls, ' ',
		EditorSaveProbeWorldSaveCalls);
	Close(saveOutput);

	{ Exercise all three prompt outcomes through the original in-game caller,
	  rather than calling GameWorldSave directly. ElementPlayerTick and
	  GameWorldSave run unchanged; the staged hooks provide only controlled
	  input/prompt results. Each route starts from the same defined world/board
	  initialization used by the direct-save and production serializer cases. }
	WorldUnload;
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	World.BoardLen[1] := 0;
	World.BoardData[1] := nil;
	World.Info.unk1 := 0;
	World.Info.Name := 'ORIGINAL';
	World.Info.IsSave := true;
	Assign(playerTickOutput, 'EDSTICK.OUT');
	Rewrite(playerTickOutput);
	for mode := 6 to 8 do begin
		if mode > 6 then begin
			WorldUnload;
			WorldCreate;
			BoardCreate;
			World.BoardCount := 1;
			World.Info.CurrentBoard := 0;
			World.BoardLen[1] := 0;
			World.BoardData[1] := nil;
			World.Info.unk1 := 0;
			World.Info.Name := 'ORIGINAL';
			World.Info.IsSave := true;
		end;
		SavedGameFileName := 'OLDNAME';
		EditorSaveProbeMode := mode;
		EditorSaveProbePromptCalls := 0;
		EditorSaveProbeSaveCalls := 0;
		EditorSaveProbeWorldSaveCalls := 0;
		EditorSaveProbeInputCalls := 0;
		GameStateElement := E_PLAYER;
		JustStarted := false;
		GamePaused := false;
		GamePlayExitRequested := false;
		TickSpeed := 0;
		TickTimeCounter := 0;
		SoundTimeCheckCounter := 0;
		TimerTicks := 0;
		UseSystemTimeForElapsed := false;
		SoundEnabled := false;
		SoundIsPlaying := false;
		SoundCurrentPriority := -1;
		SoundBlockQueueing := false;
		SoundBuffer := '';
		SoundBufferPos := 1;
		SoundDurationCounter := 1;
		SoundDurationMultiplier := 1;
		GamePlayLoop(false);
		case mode of
			6: Write(playerTickOutput, 'PLAYER-ACCEPT ');
			7: Write(playerTickOutput, 'PLAYER-EMPTY ');
			8: Write(playerTickOutput, 'PLAYER-CANCEL ');
		end;
		WriteLn(playerTickOutput, SavedGameFileName, ' ', World.Info.Name, ' ',
			Ord(World.Info.IsSave), ' ', EditorSaveProbeSaveCalls, ' ',
			EditorSaveProbeWorldSaveCalls, ' ', World.Info.Health, ' ',
			Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ', EditorSaveProbeInputCalls,
			' ', Ord(GamePlayExitRequested));
	end;
	Close(playerTickOutput);

	{ Keep the typed-key tape in its own capture so the existing three-route
	  EDSTICK oracle remains unchanged. Original PromptString and InputReadWaitKey
	  consume these keys through only the staged InputUpdate source. }
	WorldUnload;
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	World.BoardLen[1] := 0;
	World.BoardData[1] := nil;
	World.Info.unk1 := 0;
	World.Info.Name := 'ORIGINAL';
	World.Info.IsSave := true;
	SavedGameFileName := 'OLDNAME';
	EditorSaveProbeMode := 9;
	EditorSaveProbeKeyTape := 'SPLY' + KEY_LEFT + 'S' + KEY_ENTER + 'Q';
	EditorSaveProbeSaveCalls := 0;
	EditorSaveProbeWorldSaveCalls := 0;
	EditorSaveProbeInputCalls := 0;
	GameStateElement := E_PLAYER;
	JustStarted := false;
	GamePaused := false;
	GamePlayExitRequested := false;
	TickSpeed := 0;
	TickTimeCounter := 0;
	SoundTimeCheckCounter := 0;
	TimerTicks := 0;
	UseSystemTimeForElapsed := false;
	SoundEnabled := false;
	SoundIsPlaying := false;
	SoundCurrentPriority := -1;
	SoundBlockQueueing := false;
	SoundBuffer := '';
	SoundBufferPos := 1;
	SoundDurationCounter := 1;
	SoundDurationMultiplier := 1;
	Assign(cycleOutput, 'EDSTCYC.OUT');
	Rewrite(cycleOutput);
	Assign(keyboardOutput, 'EDSTKEY.OUT');
	Rewrite(keyboardOutput);
	GamePlayLoop(false);
	WriteLn(cycleOutput, 'PLAYER-KEYBOARD ', EditorSaveProbeStartTick, ' ', CurrentTick, ' ', EditorSaveProbeCycles);
	WriteLn(keyboardOutput, 'PLAYER-KEYBOARD ', SavedGameFileName, ' ',
		World.Info.Name, ' ', Ord(World.Info.IsSave), ' ',
		EditorSaveProbeSaveCalls, ' ', EditorSaveProbeWorldSaveCalls, ' ',
		World.Info.Health, ' ', Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ',
		EditorSaveProbeInputCalls, ' ', Ord(GamePlayExitRequested));
	WriteLn(keyboardOutput, 'PLAYER-KEYBOARD-STATE ',
		World.Info.CurrentBoard, ' ', World.BoardCount, ' ', Ord(GamePaused), ' ',
		Board.Stats[0].Cycle, ' ', World.Info.Score, ' ', World.Info.Ammo, ' ',
		World.Info.Gems, ' ', World.Info.Torches, ' ', World.Info.TorchTicks, ' ',
		World.Info.EnergizerTicks);

	{ Repeat the same real GamePlayLoop route with an accepted empty name and
	  Escape. Only input bytes and output capture are controlled by the staged
	  verifier; PlayerTick, GameWorldSave, and PromptString remain original. }
	for mode := 10 to 11 do begin
		World.Info.Name := 'ABCDEFGHIJKLMNOPQRST';
		WorldUnload;
		WorldCreate;
		BoardCreate;
		World.BoardCount := 1;
		World.Info.CurrentBoard := 0;
		World.BoardLen[1] := 0;
		World.BoardData[1] := nil;
		World.Info.unk1 := 0;
		World.Info.Name := 'ORIGINAL';
		World.Info.IsSave := true;
		SavedGameFileName := 'OLDNAME';
		EditorSaveProbeMode := mode;
		if mode = 10 then
			EditorSaveProbeKeyTape := 'S' + #8 + #8 + #8 + #8 + #8 + #8 + #8 + #8 + KEY_ENTER + 'Q'
		else
			EditorSaveProbeKeyTape := 'S' + KEY_ESCAPE + 'Q';
		EditorSaveProbeSaveCalls := 0;
		EditorSaveProbeWorldSaveCalls := 0;
		EditorSaveProbeInputCalls := 0;
		GameStateElement := E_PLAYER;
		JustStarted := false;
		GamePaused := false;
		GamePlayExitRequested := false;
		TickSpeed := 0;
		TickTimeCounter := 0;
		SoundTimeCheckCounter := 0;
		TimerTicks := 0;
		UseSystemTimeForElapsed := false;
		SoundEnabled := false;
		SoundIsPlaying := false;
		SoundCurrentPriority := -1;
		SoundBlockQueueing := false;
		SoundBuffer := '';
		SoundBufferPos := 1;
		SoundDurationCounter := 1;
		SoundDurationMultiplier := 1;
		GamePlayLoop(false);
		if mode = 10 then
			Write(cycleOutput, 'PLAYER-KEYBOARD-EMPTY ')
		else
			Write(cycleOutput, 'PLAYER-KEYBOARD-CANCEL ');
		WriteLn(cycleOutput, EditorSaveProbeStartTick, ' ', CurrentTick, ' ', EditorSaveProbeCycles);
		if mode = 10 then
			Write(keyboardOutput, 'PLAYER-KEYBOARD-EMPTY ')
		else
			Write(keyboardOutput, 'PLAYER-KEYBOARD-CANCEL ');
		WriteLn(keyboardOutput, SavedGameFileName, ' ', World.Info.Name, ' ',
			Ord(World.Info.IsSave), ' ', EditorSaveProbeSaveCalls, ' ',
			EditorSaveProbeWorldSaveCalls, ' ', World.Info.Health, ' ',
			Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ', EditorSaveProbeInputCalls,
			' ', Ord(GamePlayExitRequested));
		if mode = 10 then
			Write(keyboardOutput, 'PLAYER-KEYBOARD-EMPTY-STATE ')
		else
			Write(keyboardOutput, 'PLAYER-KEYBOARD-CANCEL-STATE ');
		WriteLn(keyboardOutput, World.Info.CurrentBoard, ' ', World.BoardCount, ' ',
			Ord(GamePaused), ' ', Board.Stats[0].Cycle, ' ', World.Info.Score, ' ',
			World.Info.Ammo, ' ', World.Info.Gems, ' ', World.Info.Torches, ' ',
			World.Info.TorchTicks, ' ', World.Info.EnergizerTicks);
	end;
	Close(cycleOutput);
	Close(keyboardOutput);
end.

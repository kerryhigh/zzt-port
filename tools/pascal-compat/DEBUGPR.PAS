program GameDebugPromptProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game, Input, Oop;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	caseIndex, i, j, x, y: integer;
	caseName: string[24];
	caseCommand: TString50;
	caseNames: array[1..16] of string[24];
	caseCommands: array[1..16] of TString50;

procedure SetupCase;
begin
	WorldCreate;
	Board.StatCount := 0;
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := 0;
	Board.Tiles[30][12].Element := E_PLAYER;
	Board.Tiles[30][12].Color := ElementDefs[E_PLAYER].Color;
	World.Info.Health := 100;
	World.Info.Ammo := 11;
	World.Info.Gems := 9;
	World.Info.Torches := 2;
	World.Info.TorchTicks := 3;
	World.Info.EnergizerTicks := 4;
	World.Info.BoardTimeSec := 123;
	World.Info.BoardTimeHsec := 45;
	for i := 1 to 7 do World.Info.Keys[i] := false;
	World.Info.Keys[1] := true;
	Board.Info.IsDark := false;
	DebugEnabled := false;
	Board.Tiles[30][11].Element := E_SOLID;
	Board.Tiles[30][11].Color := $1E;
	Board.Tiles[30][13].Element := E_BREAKABLE;
	Board.Tiles[30][13].Color := $2D;
	Board.Tiles[29][12].Element := E_WATER;
	Board.Tiles[29][12].Color := $3C;
	Board.Tiles[31][12].Element := E_NORMAL;
	Board.Tiles[31][12].Color := $4B;
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
	SoundBufferPos := 1;
	case caseIndex of
		10: begin
			WorldSetFlag('DEBUG');
			DebugEnabled := true;
		end;
		14, 15: begin
			WorldSetFlag('ALPHA');
			WorldSetFlag('FLAG');
			WorldSetFlag('OMEGA');
		end;
	end;
end;

procedure PrintCase;
var
	flagIndex, flagLength: integer;
begin
	Write(output, caseName,
		' ', World.Info.Health,
		' ', World.Info.Ammo,
		' ', World.Info.Gems,
		' ', World.Info.Torches,
		' ', World.Info.TorchTicks,
		' ', World.Info.EnergizerTicks,
		' ', World.Info.BoardTimeSec,
		' ', World.Info.BoardTimeHsec,
		' ', Ord(Board.Info.IsDark),
		' ', Ord(DebugEnabled),
		' ', World.Info.CurrentBoard,
		' ', Ord(World.Info.IsSave),
		' ', Board.StatCount,
		' ', Board.Stats[0].X,
		' ', Board.Stats[0].Y);
	for i := 1 to 7 do Write(output, ' ', Ord(World.Info.Keys[i]));
	for flagIndex := 1 to MAX_FLAG do begin
		flagLength := Length(World.Info.Flags[flagIndex]);
		Write(output, ' ', flagLength);
		for j := 1 to 20 do begin
			if j <= flagLength then
				Write(output, ' ', Ord(World.Info.Flags[flagIndex][j]))
			else
				Write(output, ' 0');
		end;
	end;
	for i := 0 to 3 do begin
		case i of
			0: begin x := 30; y := 11; end;
			1: begin x := 30; y := 13; end;
			2: begin x := 29; y := 12; end;
			3: begin x := 31; y := 12; end;
		end;
		Write(output, ' ', Board.Tiles[x][y].Element,
			' ', Board.Tiles[x][y].Color);
	end;
	Write(output,
		' ', SoundCurrentPriority,
		' ', Ord(SoundEnabled),
		' ', Ord(SoundBlockQueueing),
		' ', Ord(SoundIsPlaying),
		' ', Length(SoundBuffer),
		' ', SoundBufferPos);
	for i := 1 to 4 do begin
		if i <= Length(SoundBuffer) then
			Write(output, ' ', Ord(SoundBuffer[i]))
		else
			Write(output, ' 0');
	end;
	WriteLn(output);
	Flush(output);
end;

begin
	caseNames[1] := 'health'; caseCommands[1] := 'HEALTH';
	caseNames[2] := 'ammo'; caseCommands[2] := 'AMMO';
	caseNames[3] := 'keys'; caseCommands[3] := 'KEYS';
	caseNames[4] := 'torches'; caseCommands[4] := 'TORCHES';
	caseNames[5] := 'time'; caseCommands[5] := 'TIME';
	caseNames[6] := 'gems'; caseCommands[6] := 'GEMS';
	caseNames[7] := 'dark-on'; caseCommands[7] := 'DARK';
	caseNames[8] := 'dark-off'; caseCommands[8] := '-DARK';
	caseNames[9] := 'zap'; caseCommands[9] := 'ZAP';
	caseNames[10] := 'debug-off'; caseCommands[10] := '-DEBUG';
	caseNames[11] := 'debug-on'; caseCommands[11] := '+DEBUG';
	caseNames[12] := 'lowercase-health'; caseCommands[12] := 'health';
	caseNames[13] := 'plus-health'; caseCommands[13] := '+HEALTH';
	caseNames[14] := 'clear-middle-flag'; caseCommands[14] := '-FLAG';
	caseNames[15] := 'duplicate-middle-flag'; caseCommands[15] := '+FLAG';
	caseNames[16] := 'unknown'; caseCommands[16] := 'NO-SUCH-COMMAND';
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	Assign(output, 'DEBUGPR.OUT');
	Rewrite(output);
	for caseIndex := 1 to 16 do begin
		caseName := caseNames[caseIndex];
		caseCommand := caseCommands[caseIndex];
		SetupCase;
		GameDebugPromptSetProbeInput(caseCommand);
		GameDebugPrompt;
		PrintCase;
	end;
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.

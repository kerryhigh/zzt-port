program OopFlowProbe;
uses Crt, Video, GameVars, Oop, Game;
const caseCount = 30;
var
	caseId: integer;
	script: string[255];
	output: text;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

procedure SetCase(source: string; eastElement: byte);
begin
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 3;
	Board.Stats[1].P1 := 0;
	Board.Stats[1].P2 := 0;
	Board.Stats[1].P3 := 0;
	Board.Stats[1].StepX := 0;
	Board.Stats[1].StepY := 0;
	Board.Stats[1].DataPos := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $0F;
	Board.Tiles[11][10].Element := eastElement;
	Board.Tiles[11][10].Color := $2A;
	World.Info.Health := 10;
	script := source;
	if Length(script) <> 0 then begin
		GetMem(Board.Stats[1].Data, Length(script));
		Move(script[1], Board.Stats[1].Data^, Length(script));
	end;
	Board.Stats[1].DataLen := Length(script);
end;

procedure Capture(caseId: integer);
begin
	WriteLn(output, caseId,
		' ', Board.Stats[1].Cycle,
		' ', Board.Stats[1].DataPos,
		' ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' ', Board.Stats[1].P1, ' ', Board.Stats[1].P2, ' ', Board.Stats[1].P3,
		' ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY,
		' ', Board.Stats[1].DataLen,
		' ', Board.Stats[1].Under.Element, ' ', Board.Stats[1].Under.Color,
		' ', World.Info.Health, ' ', World.Info.Ammo, ' ', World.Info.Gems,
		' ', World.Info.Torches, ' ', World.Info.TorchTicks,
		' ', World.Info.EnergizerTicks, ' ', World.Info.Score,
		' ', World.Info.BoardTimeSec, ' ', World.Info.BoardTimeHsec,
		' ', World.Info.CurrentBoard, ' ', Board.StatCount,
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color);
end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	Assign(output, 'OOPFLOW.OUT');
	Rewrite(output);

	SetCase('#IDLE' + #13 + '#CYCLE 7' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(1);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(2);

	SetCase('#END' + #13 + '#CYCLE 9' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(3);

	SetCase('#ENDGAME' + #13 + '#CYCLE 7' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(4);

	SetCase('#LOCK' + #13 + '#IDLE' + #13 + '#UNLOCK' + #13 + '#END' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(5);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(6);

	SetCase('#RESTART' + #13 + '#CYCLE 9' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(7);

	SetCase('#GO EAST #CYCLE 5' + #13, E_BOARD_EDGE);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(8);

	SetCase('#GO EAST #CYCLE 5' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(9);

	SetCase('#TRY EAST #CYCLE 5' + #13, E_BOARD_EDGE);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(10);

	SetCase('#TRY EAST #CYCLE 5' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(11);

	SetCase(#13 + ':LOOP' + #13 + '#GIVE SCORE 1' + #13 + '#SEND LOOP' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(12);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(13);

	SetCase('#LOCK' + #13 + ':LOOP' + #13 + '#GIVE SCORE 1' + #13 + '#SEND LOOP' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(14);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(15);

	SetCase('#CYCLE 0' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(16);

	SetCase('#CYCLE -5' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(17);

	SetCase('#CYCLE 0 #GIVE SCORE 7' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(18);

	SetCase('#CYCLE -5 #GIVE SCORE 8' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(19);

	SetCase('#CYCLE 5 #GIVE SCORE 9' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(20);

	SetCase('#CYCLE 1 #GIVE SCORE 10' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(21);

	SetCase('#END #GIVE SCORE 11' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(22);

	SetCase('#ENDGAME #GIVE SCORE 12' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(23);

	SetCase('#IDLE #GIVE SCORE 13' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(24);

	SetCase('#RESTART #GIVE SCORE 14' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(25);

	SetCase('#CYCLE 32767' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(26);

	SetCase('#CYCLE 32768' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(27);

	SetCase('#CYCLE 65537' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(28);

	SetCase('#CYCLE 2147483648' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	Capture(29);

	SetCase('#SET READY' + #13 + '#LOCK' + #13 + ':LOOP' + #13 +
		'#GIVE SCORE 1' + #13 + '#IF READY #SEND TURN' + #13 +
		'#END' + #13 + ':TURN' + #13 + '#CLEAR READY' + #13 +
		'#SEND LOOP' + #13, E_EMPTY);
	OopExecute(1, Board.Stats[1].DataPos, 'Flow probe');
	if WorldGetFlagPosition('READY') >= 0 then
		Halt(30);
	Capture(30);

	Close(output);
end.

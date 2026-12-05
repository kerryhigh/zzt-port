program OopUnknownGiveTakeProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	caseId, errorCode: integer;
	script: string[255];
	outputFile: TString50;
	output: text;
begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	Val(ParamStr(1), caseId, errorCode);
	if (errorCode <> 0) or (caseId < 1) or (caseId > 2) then
		Halt(1);
	New(IoTmpBuf);
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 0;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $0F;
	World.Info.Health := 91;
	World.Info.Ammo := 92;
	World.Info.Gems := 93;
	World.Info.Torches := 94;
	World.Info.Score := 95;
	World.Info.BoardTimeSec := 96;
	if caseId = 1 then
		script := '#GIVE MYSTERY 9 #CYCLE 77' + #13 + '#CYCLE 5' + #13
	else
		script := '#TAKE MYSTERY 9 #CYCLE 77' + #13 + '#CYCLE 5' + #13;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	Board.Stats[1].DataPos := 0;
	OopExecute(1, Board.Stats[1].DataPos, 'Unknown counter');
	outputFile := 'OOPGU00.OUT';
	outputFile[6] := Chr(Ord('0') + (caseId div 10));
	outputFile[7] := Chr(Ord('0') + (caseId mod 10));
	Assign(output, outputFile);
	Rewrite(output);
	WriteLn(output, caseId, ' ', World.Info.Health, ' ', World.Info.Ammo,
		' ', World.Info.Gems, ' ', World.Info.Torches, ' ', World.Info.Score,
		' ', World.Info.BoardTimeSec, ' ', Board.Stats[1].Cycle,
		' ', Board.Stats[1].DataPos, ' ', Board.Stats[1].DataLen);
	Close(output);
end.

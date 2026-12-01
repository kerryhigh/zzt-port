program OopErrorProbe;
uses Crt, Video, GameVars, Oop, Game, Sounds, Elements;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	position: integer;
	script: string[255];

procedure RunCase(caseId: string; scriptText: string);
begin
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[0].X := 5;
	Board.Stats[0].Y := 5;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 0;
	Board.Stats[1].P1 := 0;
	Board.Stats[1].P2 := 0;
	Board.Stats[1].P3 := 0;
	Board.Stats[1].DataPos := 0;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $0F;
	TickTimeDuration := 0;
	SoundBlockQueueing := false;
	SoundClearQueue;
	SoundBufferPos := 0;
	SoundDurationCounter := 1;
	SoundCurrentPriority := -1;
		{ Prevent the asynchronous PIT handler from consuming queued notes. }
		SoundEnabled := false;
	script := scriptText;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	position := 0;
	OopExecute(1, position, 'OOP error probe');
	Write(output,
		caseId, '|', Board.Info.Message, '|', position, '|',
		Board.Stats[1].DataPos, '|', Board.Stats[1].Cycle, '|',
		Board.StatCount, '|', Board.Stats[Board.StatCount].X, '|',
		Board.Stats[Board.StatCount].Y, '|', Board.Stats[Board.StatCount].Cycle, '|',
		Board.Stats[Board.StatCount].P1, '|', Board.Stats[Board.StatCount].P2, '|',
		Board.Stats[Board.StatCount].P3, '|', SoundCurrentPriority, '|',
		Length(SoundBuffer), '|');
	if Length(SoundBuffer) >= 2 then
		WriteLn(output, Ord(SoundBuffer[1]), '|', Ord(SoundBuffer[2]))
	else
		WriteLn(output, '0|0');
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	TickTimeDuration := 0;
	WorldCreate;
	Assign(output, 'OOPERR.OUT');
	Rewrite(output);
	RunCase('read-direction', '#GO BOGUS'#13);
	RunCase('object-kind', '#IF ANY BOGUS'#13);
	RunCase('direction-argument', '/BOGUS'#13);
	RunCase('become-tile', '#BECOME BOGUS'#13);
	RunCase('put-zero-direction', '#PUT IDLE'#13);
	RunCase('put-tile', '#PUT EAST BOGUS'#13);
	RunCase('change-source-tile', '#CHANGE BOGUS BRICK'#13);
	RunCase('change-destination-tile', '#CHANGE BRICK BOGUS'#13);
	RunCase('unknown-command', '#NONEXISTENT'#13);
	Close(output);
end.

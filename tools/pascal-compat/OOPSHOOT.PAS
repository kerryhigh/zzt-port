program OopShootSoundProbe;
uses Crt, GameVars, Oop, Game, Sounds;
var
	caseId, byteIndex: integer;
	script: string[255];
	output: text;

procedure SetCase(value: integer);
begin
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 0;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $0F;
	Board.Tiles[11][10].Element := E_EMPTY;
	Board.Tiles[11][10].Color := $70;
	if value = 2 then begin
		Board.Tiles[11][10].Element := E_SOLID;
		Board.Tiles[11][10].Color := $0F;
	end;
	SoundEnabled := true;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundBuffer := '';
	SoundBufferPos := 1;
	SoundDurationCounter := 0;
	SoundIsPlaying := false;
	script := '#SHOOT EAST' + #13 + '#CYCLE 7' + #13 + '#END' + #13;
	Board.Stats[1].Data := @script[1];
	Board.Stats[1].DataLen := Length(script);
	Board.Stats[1].DataPos := 0;
	OopExecute(1, Board.Stats[1].DataPos, 'SHOOT sound probe');
end;

begin
	New(IoTmpBuf);
	Assign(output, 'OOPSHOT.OUT');
	Rewrite(output);
	for caseId := 1 to 2 do begin
		SetCase(caseId);
		Write(output, caseId, ' ', Board.Stats[1].DataPos, ' ', Board.Stats[1].DataLen,
			' ', Board.Stats[1].Cycle,
			' ', SoundCurrentPriority, ' ', Ord(SoundIsPlaying), ' ',
			SoundBufferPos, ' ', SoundDurationCounter, ' ', Length(SoundBuffer),
			' ', Ord(SoundBlockQueueing), ' ', Ord(SoundEnabled));
		for byteIndex := 1 to Length(SoundBuffer) do
			Write(output, ' ', Ord(SoundBuffer[byteIndex]));
		WriteLn(output);
	end;
	Close(output);
end.

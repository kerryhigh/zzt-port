program OopPlaySoundProbe;
uses Crt, Video, GameVars, Oop, Game, Sounds;
var
	caseId, byteIndex, i: integer;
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
	SoundEnabled := true;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundBuffer := '';
	SoundBufferPos := 1;
	SoundDurationCounter := 0;
	SoundIsPlaying := false;
	case value of
		1: script := '#PLAY CDE' + #13 + '#CYCLE 7' + #13 + '#END' + #13;
		2: script := '#PLAY ' + #13 + '#CYCLE 7' + #13 + '#END' + #13;
		3: script := '#PLAY CDE' + #13 + '#PLAY GHI' + #13 + '#CYCLE 9' + #13 + '#END' + #13;
		4: begin
			script := '#PLAY GHI' + #13 + '#CYCLE 5' + #13;
			SoundCurrentPriority := 4;
			SoundBuffer := #48#1#50#1#52#1#54#1;
			SoundBufferPos := 3;
			SoundDurationCounter := 6;
			SoundIsPlaying := true;
		end;
		5: begin
			script := '#PLAY CDE' + #13 + '#CYCLE 3' + #13;
			SoundBlockQueueing := true;
		end;
		6: begin
			script := '#PLAY ';
			for i := 1 to 128 do
				script := script + 'C';
			script := script + #13 + '#CYCLE 7' + #13 + '#END' + #13;
		end;
	end;
	Board.Stats[1].Data := @script[1];
	Board.Stats[1].DataLen := Length(script);
	Board.Stats[1].DataPos := 0;
	OopExecute(1, Board.Stats[1].DataPos, 'PLAY probe');
end;

begin
	New(IoTmpBuf);
	Assign(output, 'OOPPLAY.OUT');
	Rewrite(output);
	for caseId := 1 to 6 do begin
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

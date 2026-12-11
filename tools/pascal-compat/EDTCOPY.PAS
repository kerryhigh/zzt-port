program CopyStatDataToTextWindowProbe;
uses Crt, GameVars, Game, TxtWind, Video;

var
	state: TTextWindowState;
	probeOutput: text;
	probeDataPtr: pointer;
	probeI, probeLine, probeChar: integer;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

procedure SetStatData(script: string; tail: char);
begin
	if Board.Stats[1].Data <> nil then
		FreeMem(Board.Stats[1].Data, Board.Stats[1].DataLen + 1);
	Board.Stats[1].DataLen := Length(script);
	GetMem(Board.Stats[1].Data, Board.Stats[1].DataLen + 1);
	probeDataPtr := Board.Stats[1].Data;
	for probeI := 1 to Board.Stats[1].DataLen do begin
		Move(script[probeI], probeDataPtr^, 1);
		AdvancePointer(probeDataPtr, 1);
	end;
	Move(tail, probeDataPtr^, 1);
end;

procedure SetRepeatedStatData(dataLength: integer; value, tail: char);
begin
	if Board.Stats[1].Data <> nil then
		FreeMem(Board.Stats[1].Data, Board.Stats[1].DataLen + 1);
	Board.Stats[1].DataLen := dataLength;
	GetMem(Board.Stats[1].Data, Board.Stats[1].DataLen + 1);
	probeDataPtr := Board.Stats[1].Data;
	for probeI := 1 to Board.Stats[1].DataLen do begin
		Move(value, probeDataPtr^, 1);
		AdvancePointer(probeDataPtr, 1);
	end;
	Move(tail, probeDataPtr^, 1);
end;

procedure CaptureCase(caseId: integer);
begin
	CopyStatDataToTextWindow(1, state);
	Write(probeOutput, caseId, ' ', state.LineCount);
	for probeLine := 1 to state.LineCount do begin
		Write(probeOutput, ' ', Length(state.Lines[probeLine]^));
		for probeChar := 1 to Length(state.Lines[probeLine]^) do
			Write(probeOutput, ' ', Ord(state.Lines[probeLine]^[probeChar]));
	end;
	WriteLn(probeOutput);
	TextWindowFree(state);
end;

begin
	VideoWriteText := QuietWrite;
	Board.StatCount := 1;
	Board.Stats[1].Data := nil;
	Board.Stats[1].DataLen := 0;
	Assign(probeOutput, 'EDTCOPY.OUT');
	Rewrite(probeOutput);

	SetStatData('A'#13'B', '!');
	CaptureCase(1);
	SetStatData('A'#13'B', #13);
	CaptureCase(2);
	SetStatData(#13#13, '!');
	CaptureCase(3);
	SetStatData(#128#0#255, #13);
	CaptureCase(4);
	SetRepeatedStatData(60, 'A', #13);
	CaptureCase(5);
	SetStatData('XYZ', '!');
	CaptureCase(6);
	SetStatData('', #13);
	CaptureCase(7);
	SetRepeatedStatData(260, 'A', #13);
	CaptureCase(8);

	if Board.Stats[1].Data <> nil then
		FreeMem(Board.Stats[1].Data, Board.Stats[1].DataLen + 1);
	Close(probeOutput);
end.

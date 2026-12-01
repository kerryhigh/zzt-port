program OopPutPushProbe;
uses Crt, Video, GameVars, Oop, Game, Sounds;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
const fieldCount = 71;
var
	caseId, errorCode, position, x, y, statId, i, fieldIndex: integer;
	fields: array[1..fieldCount] of integer;
	script: string[255];
	outputFile: TString50;
	output: text;

procedure AddField(value: integer);
begin
	fieldIndex := fieldIndex + 1;
	if fieldIndex > fieldCount then
		Halt(2);
	fields[fieldIndex] := value;
end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	Val(ParamStr(1), caseId, errorCode);
	if (errorCode <> 0) or (caseId < 1) or (caseId > 2) then
		Halt(1);

	New(IoTmpBuf);
	WorldCreate;
	BoardCreate;
	for y := 0 to BOARD_HEIGHT do
		for x := 0 to BOARD_WIDTH do begin
			Board.Tiles[x][y].Element := E_EMPTY;
			Board.Tiles[x][y].Color := 0;
		end;

	Board.StatCount := 2;
	Board.Stats[0] := StatTemplateDefault;
	Board.Stats[1] := StatTemplateDefault;
	Board.Stats[2] := StatTemplateDefault;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 3;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := 0;
	Board.Stats[2].X := 11;
	Board.Stats[2].Y := 10;
	Board.Stats[2].Cycle := ElementDefs[E_BOULDER].Cycle;
	Board.Stats[2].Under.Element := E_EMPTY;
	Board.Stats[2].Under.Color := 0;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $0F;
	Board.Tiles[11][10].Element := E_BOULDER;
	Board.Tiles[11][10].Color := $2A;
	Board.Tiles[12][10].Color := $17;
	if caseId = 2 then begin
		Board.Tiles[12][10].Element := E_SOLID;
		Board.Tiles[12][10].Color := $0F;
	end;

	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
	SoundBufferPos := 1;
	SoundDurationCounter := 1;
	CurrentStatTicked := 1;
	script := '#PUT EAST SOLID' + #13 + '#END' + #13;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	position := 0;
	OopExecute(1, position, 'PUT push probe');

	fieldIndex := 0;
	AddField(caseId);
	AddField(position);
	AddField(Board.Stats[1].DataPos);
	AddField(Board.StatCount);
	AddField(CurrentStatTicked);
	for x := 10 to 13 do begin
		AddField(Board.Tiles[x][10].Element);
		AddField(Board.Tiles[x][10].Color);
	end;
	for statId := 0 to 2 do begin
		if statId <= Board.StatCount then begin
			AddField(Board.Stats[statId].X);
			AddField(Board.Stats[statId].Y);
			AddField(Board.Stats[statId].StepX);
			AddField(Board.Stats[statId].StepY);
			AddField(Board.Stats[statId].Cycle);
			AddField(Board.Stats[statId].P1);
			AddField(Board.Stats[statId].P2);
			AddField(Board.Stats[statId].P3);
			AddField(Board.Stats[statId].Follower);
			AddField(Board.Stats[statId].Leader);
			AddField(Board.Stats[statId].Under.Element);
			AddField(Board.Stats[statId].Under.Color);
			AddField(Board.Stats[statId].DataPos);
			AddField(Board.Stats[statId].DataLen);
		end else
			for i := 1 to 14 do
				AddField(-999);
	end;
	AddField(SoundCurrentPriority);
	if SoundIsPlaying then AddField(1) else AddField(0);
	AddField(Length(SoundBuffer));
	AddField(SoundBufferPos);
	for i := 1 to 12 do begin
		if i <= Length(SoundBuffer) then
			AddField(Ord(SoundBuffer[i]))
		else
			AddField(0);
	end;
	if fieldIndex <> fieldCount then
		Halt(3);

	outputFile := 'OOPPS00.OUT';
	outputFile[6] := Chr(Ord('0') + (caseId div 10));
	outputFile[7] := Chr(Ord('0') + (caseId mod 10));
	Assign(output, outputFile);
	Rewrite(output);
	Write(output, fields[1]);
	for i := 2 to fieldCount do
		Write(output, ' ', fields[i]);
	WriteLn(output);
	Close(output);
end.

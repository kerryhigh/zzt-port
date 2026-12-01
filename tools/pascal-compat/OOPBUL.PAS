program OopShootProjectileProbe;
uses Crt, Video, GameVars, Oop, Game, Sounds, Elements;
const fieldCount = 62;
var
	caseId, position, x, y, statId, i, fieldIndex: integer;
	writeCount: integer;
	fields: array[1..fieldCount] of integer;
	script: string[255];
	output: text;

{$F+}
procedure CountWrite(x, y, color: byte; text: TVideoLine);
begin
	Inc(writeCount);
end;
{$F-}

procedure AddField(value: integer);
begin
	fieldIndex := fieldIndex + 1;
	if fieldIndex > fieldCount then
		Halt(2);
	fields[fieldIndex] := value;
end;

procedure RunCase(id: integer);
var
	targetElement: byte;
begin
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[0] := StatTemplateDefault;
	Board.Stats[1] := StatTemplateDefault;
	Board.Stats[2] := StatTemplateDefault;
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].StepX := 1;
	Board.Stats[1].StepY := 0;
	Board.Stats[1].Cycle := 3;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := 0;
	Board.Tiles[30][12].Element := E_PLAYER;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $0F;
	Board.Tiles[11][10].Color := $2A;
	if id = 1 then
		targetElement := E_EMPTY
	else if id = 2 then begin
		targetElement := E_WATER;
		Board.Tiles[11][10].Color := $17;
	end else if id = 3 then begin
		targetElement := E_SOLID;
		Board.Tiles[11][10].Color := $0F;
	end else begin
		targetElement := E_BREAKABLE;
		Board.Tiles[11][10].Color := $2E;
	end;
	Board.Tiles[11][10].Element := targetElement;
	World.Info.EnergizerTicks := 0;
	SoundEnabled := true;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundBuffer := '';
	SoundBufferPos := 1;
	SoundDurationCounter := 0;
	SoundIsPlaying := false;
	CurrentStatTicked := 1;
	if id = 2 then
		script := '#SHOOT FLOW' + #13 + '#CYCLE 7' + #13 + '#END' + #13
	else
		script := '#SHOOT EAST' + #13 + '#CYCLE 7' + #13 + '#END' + #13;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	Board.Stats[1].DataPos := 0;
	position := 0;
	writeCount := 0;
	OopExecute(1, position, 'SHOOT projectile probe');

	fieldIndex := 0;
	AddField(id);
	AddField(position);
	AddField(Board.Stats[1].DataPos);
	AddField(Board.Stats[1].Cycle);
	AddField(Board.StatCount);
	AddField(CurrentStatTicked);
	AddField(Ord(Board.Tiles[10][10].Element));
	AddField(Board.Tiles[10][10].Color);
	AddField(Ord(Board.Tiles[11][10].Element));
	AddField(Board.Tiles[11][10].Color);
	for statId := 1 to 2 do begin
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
			AddField(Ord(Board.Stats[statId].Under.Element));
			AddField(Board.Stats[statId].Under.Color);
			AddField(Board.Stats[statId].DataPos);
			AddField(Board.Stats[statId].DataLen);
		end else
			for i := 1 to 14 do AddField(-999);
	end;
	AddField(SoundCurrentPriority);
	if SoundIsPlaying then AddField(1) else AddField(0);
	AddField(SoundBufferPos);
	AddField(SoundDurationCounter);
	AddField(Length(SoundBuffer));
	if SoundBlockQueueing then AddField(1) else AddField(0);
	if SoundEnabled then AddField(1) else AddField(0);
	for i := 1 to 16 do begin
		if i <= Length(SoundBuffer) then
			AddField(Ord(SoundBuffer[i]))
		else
			AddField(0);
	end;
	AddField(writeCount);
	if fieldIndex <> fieldCount then
		Halt(3);

	Write(output, fields[1]);
	for i := 2 to fieldCount do Write(output, ' ', fields[i]);
	WriteLn(output);
end;

begin
	VideoWriteText := CountWrite;
	New(IoTmpBuf);
	TickSpeed := 4;
	InitElementsGame;
	Assign(output, 'OOPBUL.OUT');
	Rewrite(output);
	for caseId := 1 to 4 do RunCase(caseId);
	Close(output);
	Dispose(IoTmpBuf);
end.

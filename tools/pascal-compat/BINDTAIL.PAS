program BindTailProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
type
	PByte = ^Byte;
const
	sourceSmall: string[255] = '#BIND TARGET'#13'#CYCLE 5'#13'#END'#13;
	sourceLarge: string[255] = '#BIND TARGET'#13'#CYCLE 5'#13'#END'#13'123456789';
	targetSource: string[255] = '@TARGET'#13'#CYCLE 9'#13'#END'#13;
var
	output: text;
	template: TStat;
	position, requestSize, tailSize, errorCode: integer;
	sameTailAllocation: boolean;
	positiveAllocationState: integer;
	scenario: string[4];
	sourceDataSmall, sourceDataLarge, firstData, secondData: pointer;
	replacement, tailSource: string[255];
	i: integer;
function LinearAddress(value: PByte): longint;
begin
	LinearAddress := (LongInt(Seg(value^)) * 16) + LongInt(Ofs(value^));
end;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	scenario := ParamStr(1);
	if (Length(scenario) < 2) or (Length(scenario) > 4) then Halt(1);
	if scenario = 'N0' then
		requestSize := 0
	else begin
		if scenario[1] <> 'T' then Halt(1);
		Val(Copy(scenario, 2, Length(scenario) - 1), requestSize, errorCode);
		if errorCode <> 0 then Halt(1);
		if (requestSize <> 0) and (requestSize <> 1) and
			((requestSize < 26) or (requestSize > 70)) and (requestSize <> 255) then Halt(1);
	end;
	BoardCreate;
	if scenario = 'N0' then begin
		FillChar(template, SizeOf(template), 0);
		FillChar(replacement, SizeOf(replacement), Ord('X'));
		replacement[0] := Chr(0);
		template.Data := @replacement[1];
		template.DataLen := 0;
		AddStat(15, 10, E_OBJECT, $0F, 4, template);
		firstData := Board.Stats[1].Data;
		replacement[0] := Chr(1);
		replacement[1] := 'Q';
		template.DataLen := 1;
		AddStat(16, 10, E_OBJECT, $0F, 4, template);
		secondData := Board.Stats[2].Data;
		positiveAllocationState := 0;
		if Board.Stats[2].DataLen = 1 then
			positiveAllocationState := positiveAllocationState + 1;
		if secondData <> nil then
			positiveAllocationState := positiveAllocationState + 2;
		if (secondData <> nil) and (Board.Stats[2].DataLen = 1) then
			if PByte(secondData)^ = Ord('Q') then
				positiveAllocationState := positiveAllocationState + 4;
		Assign(output, scenario + '.OUT');
		Rewrite(output);
		WriteLn(output, scenario, ' ', Ord(firstData <> nil), ' ',
			Ord(firstData = secondData), ' ', positiveAllocationState);
		Close(output);
	end else begin
	Board.StatCount := 5;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Tiles[10][10].Element := E_OBJECT;
	GetMem(Board.Stats[1].Data, Length(sourceSmall));
	Move(sourceSmall[1], Board.Stats[1].Data^, Length(sourceSmall));
	Board.Stats[1].DataLen := Length(sourceSmall);
	sourceDataSmall := Board.Stats[1].Data;
	Board.Stats[2].X := 11;
	Board.Stats[2].Y := 10;
	Board.Tiles[11][10].Element := E_OBJECT;
	GetMem(Board.Stats[2].Data, Length(sourceLarge));
	Move(sourceLarge[1], Board.Stats[2].Data^, Length(sourceLarge));
	Board.Stats[2].DataLen := Length(sourceLarge);
	sourceDataLarge := Board.Stats[2].Data;
	Board.Stats[3].X := 12;
	Board.Stats[3].Y := 10;
	Board.Tiles[12][10].Element := E_OBJECT;
	GetMem(Board.Stats[3].Data, Length(targetSource));
	Move(targetSource[1], Board.Stats[3].Data^, Length(targetSource));
	Board.Stats[3].DataLen := Length(targetSource);
	Board.Stats[4].X := 13;
	Board.Stats[4].Y := 10;
	Board.Tiles[13][10].Element := E_OBJECT;
	Board.Stats[4].Data := sourceDataSmall;
	Board.Stats[4].DataLen := Length(sourceSmall);
	Board.Stats[5].X := 14;
	Board.Stats[5].Y := 10;
	Board.Tiles[14][10].Element := E_OBJECT;
	Board.Stats[5].Data := sourceDataLarge;
	Board.Stats[5].DataLen := Length(sourceLarge);
	position := 0;
	OopExecute(1, position, 'Bind small block');
	position := 0;
	OopExecute(2, position, 'Bind large block');
	FillChar(template, SizeOf(template), 0);
	FillChar(replacement, SizeOf(replacement), Ord('X'));
	replacement[0] := Chr(requestSize);
	template.Data := @replacement[1];
	template.DataLen := requestSize;
	AddStat(15, 10, E_OBJECT, $0F, 4, template);
	firstData := Board.Stats[6].Data;
	tailSize := 63 - requestSize;
	FillChar(tailSource, SizeOf(tailSource), Ord('Y'));
	if tailSize <= 0 then tailSize := 1;
	tailSource[0] := Chr(tailSize);
	template.Data := @tailSource[1];
	template.DataLen := tailSize;
	AddStat(16, 10, E_OBJECT, $0F, 4, template);
	secondData := Board.Stats[7].Data;
	sameTailAllocation := false;
	if (firstData <> nil) and (secondData <> nil) then begin
		if requestSize = 0 then
			sameTailAllocation := firstData = secondData
		else
			sameTailAllocation :=
				(LinearAddress(PByte(secondData)) - LinearAddress(PByte(firstData))) = requestSize;
	end;
	Assign(output, scenario + '.OUT');
	Rewrite(output);
	WriteLn(output, scenario, ' ', Ord(firstData = sourceDataSmall), ' ',
		Ord(sameTailAllocation), ' ', Ord(secondData = sourceDataLarge));
	Close(output);
	end;
end.

program BindOrder;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
const
	sourceOne: string[255] = '#BIND TARGET'#13'#CYCLE 5'#13'#END'#13;
	sourceTwo: string[255] = '#BIND TARGET'#13'#CYCLE 5'#13'#END'#13;
	targetSource: string[255] = '@TARGET'#13'#CYCLE 9'#13'#END'#13;
	replacementOne: string[255] = 'XXXXXXXXXXXX'#13'#CYCLE 7'#13'#END'#13;
	replacementTwo: string[255] = 'XXXXXXXXXXXX'#13'#CYCLE 8'#13'#END'#13;
var
	output: text;
	template: TStat;
	position: integer;
	sourceDataOne, sourceDataTwo: pointer;
	firstData, secondData, targetData: pointer;
	statIndex, byteIndex: integer;
	dataSnapshot: array[1..27] of byte;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	BoardCreate;
	Board.StatCount := 5;
	FillChar(Board.Stats[1], SizeOf(TStat) * 5, 0);
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Tiles[10][10].Element := E_OBJECT;
	GetMem(Board.Stats[1].Data, Length(sourceOne));
	Move(sourceOne[1], Board.Stats[1].Data^, Length(sourceOne));
	Board.Stats[1].DataLen := Length(sourceOne);
	sourceDataOne := Board.Stats[1].Data;
	Board.Stats[2].X := 11;
	Board.Stats[2].Y := 10;
	Board.Tiles[11][10].Element := E_OBJECT;
	GetMem(Board.Stats[2].Data, Length(sourceTwo));
	Move(sourceTwo[1], Board.Stats[2].Data^, Length(sourceTwo));
	Board.Stats[2].DataLen := Length(sourceTwo);
	sourceDataTwo := Board.Stats[2].Data;
	Board.Stats[3].X := 12;
	Board.Stats[3].Y := 10;
	Board.Tiles[12][10].Element := E_OBJECT;
	GetMem(Board.Stats[3].Data, Length(targetSource));
	Move(targetSource[1], Board.Stats[3].Data^, Length(targetSource));
	Board.Stats[3].DataLen := Length(targetSource);
	targetData := Board.Stats[3].Data;
	Board.Stats[4].X := 13;
	Board.Stats[4].Y := 10;
	Board.Tiles[13][10].Element := E_OBJECT;
	Board.Stats[4].Data := sourceDataOne;
	Board.Stats[4].DataLen := Length(sourceOne);
	Board.Stats[5].X := 14;
	Board.Stats[5].Y := 10;
	Board.Tiles[14][10].Element := E_OBJECT;
	Board.Stats[5].Data := sourceDataTwo;
	Board.Stats[5].DataLen := Length(sourceTwo);
	Board.Tiles[15][10].Element := E_EMPTY;
	Board.Tiles[15][10].Color := $70;
	Board.Tiles[16][10].Element := E_EMPTY;
	Board.Tiles[16][10].Color := $70;
	Assign(output, 'BINDORDR.OUT');
	Rewrite(output);
	WriteLn(output, 'started');
	Flush(output);
	position := 0;
	OopExecute(1, position, 'Bind first source');
	position := 0;
	OopExecute(2, position, 'Bind second source');
	WriteLn(output, 'bound');
	Flush(output);
	FillChar(template, SizeOf(template), 0);
	template.Data := @replacementOne[1];
	template.DataLen := Length(replacementOne);
	AddStat(15, 10, E_OBJECT, $0F, 4, template);
	firstData := Board.Stats[6].Data;
	template.Data := @replacementTwo[1];
	AddStat(16, 10, E_OBJECT, $0F, 4, template);
	secondData := Board.Stats[7].Data;
	WriteLn(output, 'reuse ', Ord(firstData = sourceDataOne), ' ', Ord(firstData = sourceDataTwo), ' ',
		Ord(secondData = sourceDataOne), ' ', Ord(secondData = sourceDataTwo));
	position := 13;
	OopExecute(4, position, 'First alias after two reuse allocations');
	position := 13;
	OopExecute(5, position, 'Second alias after two reuse allocations');
	WriteLn(output, 'followers ', Board.Stats[4].Cycle, ' ', Board.Stats[5].Cycle);
	Write(output, 'capture ', Board.StatCount);
	for statIndex := 1 to 7 do begin
		with Board.Stats[statIndex] do
			Write(output, ' ', X, ' ', Y, ' ', StepX, ' ', StepY, ' ', Cycle,
				' ', P1, ' ', P2, ' ', P3, ' ', Follower, ' ', Leader,
				' ', Under.Element, ' ', Under.Color, ' ', DataPos, ' ', DataLen);
	end;
	Write(output,
		' ', Ord(Board.Stats[1].Data = targetData),
		' ', Ord(Board.Stats[2].Data = targetData),
		' ', Ord(Board.Stats[3].Data = targetData),
		' ', Ord(Board.Stats[1].Data = Board.Stats[2].Data),
		' ', Ord(Board.Stats[4].Data = sourceDataOne),
		' ', Ord(Board.Stats[5].Data = sourceDataTwo),
		' ', Ord(Board.Stats[4].Data = Board.Stats[6].Data),
		' ', Ord(Board.Stats[5].Data = Board.Stats[7].Data),
		' ', Ord(Board.Stats[6].Data <> Board.Stats[7].Data),
		' ', Board.Tiles[15][10].Element, ' ', Board.Tiles[15][10].Color,
		' ', Board.Tiles[16][10].Element, ' ', Board.Tiles[16][10].Color);
	for statIndex := 1 to 7 do begin
		FillChar(dataSnapshot, SizeOf(dataSnapshot), 0);
		if Board.Stats[statIndex].DataLen > SizeOf(dataSnapshot) then Halt(2);
		if Board.Stats[statIndex].DataLen > 0 then
			Move(Board.Stats[statIndex].Data^, dataSnapshot, Board.Stats[statIndex].DataLen);
		for byteIndex := 1 to SizeOf(dataSnapshot) do begin
			if byteIndex <= Board.Stats[statIndex].DataLen then
				Write(output, ' ', dataSnapshot[byteIndex])
			else
				Write(output, ' -1');
		end;
	end;
	WriteLn(output);
	Close(output);
end.

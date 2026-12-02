program BindRepeat;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
function ByteAt(data: pointer; offset: integer): byte;
var
	value: byte;
begin
	AdvancePointer(data, offset);
	Move(data^, value, 1);
	ByteAt := value;
end;
{$F-}
const
	sourceScript: string[255] = '#BIND TARGET1'#13'#END'#13;
	guardScript: string[255] = '@GUARD'#13'#END'#13;
	targetOneScript: string[255] = '@TARGET1'#13'#BIND TARGET2'#13'#CYCLE 9'#13'#END'#13;
	targetTwoScript: string[255] = '@TARGET2'#13'#CYCLE 7'#13'#END'#13;
var
	output: text;
	template: TStat;
	position, statIndex, byteIndex: integer;
	sourceData, targetOneData, targetTwoData: pointer;
	replacement: string[255];
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	BoardCreate;
	Board.Tiles[10][10].Color := $12;
	Board.Tiles[11][10].Color := $23;
	Board.Tiles[12][10].Color := $34;
	Board.Tiles[13][10].Color := $45;
	Board.Tiles[14][10].Color := $56;
	Board.Tiles[20][10].Color := $67;
	FillChar(template, SizeOf(template), 0);
	template.Data := @sourceScript[1];
	template.DataLen := Length(sourceScript);
	AddStat(10, 10, E_OBJECT, $0F, 4, template);
	sourceData := Board.Stats[1].Data;
	template.Data := @guardScript[1];
	template.DataLen := Length(guardScript);
	AddStat(11, 10, E_OBJECT, $0F, 4, template);
	template.Data := @targetOneScript[1];
	template.DataLen := Length(targetOneScript);
	AddStat(12, 10, E_OBJECT, $0F, 4, template);
	targetOneData := Board.Stats[3].Data;
	template.Data := @targetTwoScript[1];
	template.DataLen := Length(targetTwoScript);
	AddStat(13, 10, E_OBJECT, $0F, 4, template);
	targetTwoData := Board.Stats[4].Data;

	Board.StatCount := 5;
	Board.Stats[5] := Board.Stats[3];
	Board.Stats[5].X := 14;
	Board.Stats[5].Y := 10;
	Board.Stats[5].Under := Board.Tiles[14][10];
	Board.Stats[5].DataPos := 0;
	Board.Tiles[14][10].Element := E_OBJECT;
	Board.Tiles[14][10].Color := $0F;

	Assign(output, 'BINDRPT.OUT');
	Rewrite(output);
	position := 0;
	OopExecute(1, position, 'Two repeated target changes');
	Write(output, 'bind ', Board.StatCount, ' ', position,
		' ', Board.Stats[1].Cycle, ' ', Board.Stats[2].Cycle,
		' ', Board.Stats[3].Cycle, ' ', Board.Stats[4].Cycle,
		' ', Board.Stats[1].DataLen, ' ', Board.Stats[2].DataLen,
		' ', Board.Stats[3].DataLen, ' ', Board.Stats[4].DataLen,
		' ', Board.Stats[5].DataLen,
		' ', Ord(Board.Stats[1].Data = targetTwoData),
		' ', Ord(Board.Stats[1].Data = targetOneData),
		' ', Ord(Board.Stats[3].Data = targetOneData),
		' ', Ord(Board.Stats[5].Data = targetOneData),
		' ', Ord(Board.Stats[3].Data = Board.Stats[5].Data),
		' ', Ord(Board.Stats[4].Data = targetTwoData),
		' ', ByteAt(Board.Stats[1].Data, 0),
		' ', ByteAt(Board.Stats[2].Data, 0),
		' ', ByteAt(Board.Stats[3].Data, 0),
		' ', ByteAt(Board.Stats[4].Data, 0),
		' ', ByteAt(Board.Stats[5].Data, 0));
	WriteLn(output);
	Flush(output);

	replacement := '';
	for byteIndex := 1 to Length(targetOneScript) do
		replacement := replacement + 'R';
	template.Data := @replacement[1];
	template.DataLen := Length(replacement);
	AddStat(20, 10, E_OBJECT, $0F, 4, template);

	Write(output, 'final ', Board.StatCount);
	for statIndex := 1 to 6 do begin
		with Board.Stats[statIndex] do
			Write(output, ' ', X, ' ', Y, ' ', Cycle, ' ', DataPos, ' ', DataLen,
				' ', Follower, ' ', Leader, ' ', Under.Element, ' ', Under.Color);
	end;
	Write(output,
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' ', Board.Tiles[12][10].Element, ' ', Board.Tiles[12][10].Color,
		' ', Board.Tiles[13][10].Element, ' ', Board.Tiles[13][10].Color,
		' ', Board.Tiles[14][10].Element, ' ', Board.Tiles[14][10].Color,
		' ', Board.Tiles[20][10].Element, ' ', Board.Tiles[20][10].Color,
		' ', Ord(Board.Stats[1].Data = targetTwoData),
		' ', Ord(Board.Stats[1].Data = targetOneData),
		' ', Ord(Board.Stats[3].Data = targetOneData),
		' ', Ord(Board.Stats[5].Data = targetOneData),
		' ', Ord(Board.Stats[6].Data = targetOneData),
		' ', Ord(Board.Stats[3].Data = Board.Stats[5].Data),
		' ', Ord(Board.Stats[5].Data = Board.Stats[6].Data),
		' ', Ord(Board.Stats[1].Data = Board.Stats[4].Data),
		' ', Ord(Board.Stats[6].Data = targetTwoData),
		' ', Ord(Board.Stats[6].Data = sourceData),
		' ', Ord(Board.Stats[3].Data = Board.Stats[6].Data));
	for statIndex := 1 to 6 do
		for byteIndex := 0 to Board.Stats[statIndex].DataLen - 1 do
			Write(output, ' ', ByteAt(Board.Stats[statIndex].Data, byteIndex));
	WriteLn(output);
	Close(output);
end.

program BindReverseFit;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
function FirstByte(data: pointer): byte;
var
	value: byte;
begin
	Move(data^, value, 1);
	FirstByte := value;
end;
{$F-}
const
	blockSmall: string[24] = 'AAAAAAAAAAAAAAAAAAAAAAAA';
	guardOne: string[12] = 'GGGGGGGGGGGG';
	blockLarge: string[48] = 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB';
	guardTwo: string[16] = 'HHHHHHHHHHHHHHHH';
	replacementSmall: string[20] = 'SSSSSSSSSSSSSSSSSSSS';
	replacementLarge: string[40] = 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL';
var
	output: text;
	template: TStat;
	statIndex: integer;
	dataSmall, dataLarge, dataGuardOne, dataGuardTwo: pointer;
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
	Board.Tiles[20][10].Color := $56;
	Board.Tiles[21][10].Color := $67;
	FillChar(template, SizeOf(template), 0);
	template.Data := @blockSmall[1];
	template.DataLen := Length(blockSmall);
	AddStat(10, 10, E_OBJECT, $0F, 4, template);
	dataSmall := Board.Stats[1].Data;
	template.Data := @guardOne[1];
	template.DataLen := Length(guardOne);
	AddStat(11, 10, E_OBJECT, $0F, 4, template);
	dataGuardOne := Board.Stats[2].Data;
	template.Data := @blockLarge[1];
	template.DataLen := Length(blockLarge);
	AddStat(12, 10, E_OBJECT, $0F, 4, template);
	dataLarge := Board.Stats[3].Data;
	template.Data := @guardTwo[1];
	template.DataLen := Length(guardTwo);
	AddStat(13, 10, E_OBJECT, $0F, 4, template);
	dataGuardTwo := Board.Stats[4].Data;

	{ Release the later 48-byte block first, then the lower-address 24-byte
	  block. A 20-byte request must still choose the lower-address block. }
	RemoveStat(3);
	RemoveStat(1);
	template.Data := @replacementSmall[1];
	template.DataLen := Length(replacementSmall);
	AddStat(21, 10, E_OBJECT, $0F, 4, template);
	template.Data := @replacementLarge[1];
	template.DataLen := Length(replacementLarge);
	AddStat(20, 10, E_OBJECT, $0F, 4, template);

	Assign(output, 'BINREV.OUT');
	Rewrite(output);
	Write(output, 'capture ', Board.StatCount);
	for statIndex := 1 to 4 do begin
		with Board.Stats[statIndex] do
			Write(output, ' ', X, ' ', Y, ' ', Cycle, ' ', DataPos, ' ', DataLen,
				' ', Under.Element, ' ', Under.Color);
	end;
	Write(output,
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[12][10].Element, ' ', Board.Tiles[12][10].Color,
		' ', Board.Tiles[20][10].Element, ' ', Board.Tiles[20][10].Color,
		' ', Board.Tiles[21][10].Element, ' ', Board.Tiles[21][10].Color,
		' ', Ord(Board.Stats[4].Data = dataLarge),
		' ', Ord(Board.Stats[4].Data = dataSmall),
		' ', Ord(Board.Stats[3].Data = dataSmall),
		' ', Ord(Board.Stats[3].Data = dataLarge),
		' ', Ord(Board.Stats[3].Data = Board.Stats[4].Data),
		' ', Ord(Board.Stats[4].Data = dataGuardOne),
		' ', Ord(Board.Stats[3].Data = dataGuardOne),
		' ', Ord(Board.Stats[3].Data = dataGuardTwo),
		' ', Ord(Board.Stats[1].Data = dataGuardOne),
		' ', Ord(Board.Stats[2].Data = dataGuardTwo),
		' ', FirstByte(Board.Stats[4].Data),
		' ', FirstByte(Board.Stats[3].Data),
		' ', FirstByte(Board.Stats[1].Data),
		' ', FirstByte(Board.Stats[2].Data));
	WriteLn(output);
	Close(output);
end.

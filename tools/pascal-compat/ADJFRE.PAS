program AdjacentFreeProbe;
uses Crt, Video, GameVars, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
function FirstByte(data: pointer): byte;
var
	value: byte;
begin
	Move(data^, value, 1);
	FirstByte := value;
end;
const
	smallLength = 32;
	largeLength = 48;
	keeperLength = 16;
	replacementLength = 64;
var
	output: text;
	template: TStat;
	blockSmall: string[32];
	blockLarge: string[48];
	keeperScript: string[16];
	replacement: string[64];
	replacementBytes: array[1..replacementLength] of byte;
	dataSmall, dataLarge, dataKeeper: pointer;
	statCountAfterRemove: integer;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	BoardCreate;
	Board.Tiles[10][10].Color := $12;
	Board.Tiles[11][10].Color := $23;
	Board.Tiles[12][10].Color := $34;
	Board.Tiles[20][10].Color := $67;
	FillChar(blockSmall, SizeOf(blockSmall), Ord('A'));
	blockSmall[0] := Chr(smallLength);
	FillChar(blockLarge, SizeOf(blockLarge), Ord('B'));
	blockLarge[0] := Chr(largeLength);
	FillChar(keeperScript, SizeOf(keeperScript), Ord('K'));
	keeperScript[0] := Chr(keeperLength);
	FillChar(replacement, SizeOf(replacement), Ord('R'));
	replacement[0] := Chr(replacementLength);
	FillChar(template, SizeOf(template), 0);

	template.Data := @blockSmall[1];
	template.DataLen := smallLength;
	AddStat(10, 10, E_OBJECT, $0F, 4, template);
	dataSmall := Board.Stats[1].Data;
	template.Data := @blockLarge[1];
	template.DataLen := largeLength;
	AddStat(11, 10, E_OBJECT, $0F, 4, template);
	dataLarge := Board.Stats[2].Data;
	template.Data := @keeperScript[1];
	template.DataLen := keeperLength;
	AddStat(12, 10, E_OBJECT, $0F, 4, template);
	dataKeeper := Board.Stats[3].Data;

	{ The first two AddStat allocations are consecutive. Removing them in
	  array order creates the adjacent-free pair before the keeper block. }
	RemoveStat(1);
	RemoveStat(1);
	statCountAfterRemove := Board.StatCount;
	template.Data := @replacement[1];
	template.DataLen := replacementLength;
	AddStat(20, 10, E_OBJECT, $0F, 4, template);
	Move(Board.Stats[2].Data^, replacementBytes, SizeOf(replacementBytes));

	Assign(output, 'ADJFRE.OUT');
	Rewrite(output);
	Write(output, 'capture ', statCountAfterRemove, ' ', Board.StatCount,
		' ', Board.Stats[1].DataLen,
		' ', FirstByte(Board.Stats[1].Data),
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' ', Board.Tiles[12][10].Element, ' ', Board.Tiles[12][10].Color,
		' ', Board.Stats[2].X, ' ', Board.Stats[2].Y, ' ', Board.Stats[2].Cycle,
		' ', Board.Stats[2].DataLen, ' ', Board.Stats[2].Under.Element,
		' ', Board.Stats[2].Under.Color,
		' ', Ord(Board.Stats[2].Data = dataSmall),
		' ', Ord(Board.Stats[2].Data = dataLarge),
		' ', Ord(Board.Stats[2].Data = dataKeeper),
		' ', replacementBytes[1],
		' ', replacementBytes[replacementLength],
		' ', FirstByte(Board.Stats[1].Data),
		' ', Board.Tiles[20][10].Element, ' ', Board.Tiles[20][10].Color,
		' ', Board.Stats[2].DataPos,
		' ', Ord(Board.Stats[1].Data = dataKeeper));
	Close(output);
end.

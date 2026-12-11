program StatAddOutOfMemoryProbe;
{$M 16384,1,20400}
uses Crt, Video, GameVars, Game;
const
	HeapSlack = 128;
var
	output: text;
	scriptData: array[1..255] of char;
	template: TStat;
	heapReserve: pointer;
	available, reserveSize: word;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

begin
	VideoWriteText := QuietWrite;
	FillChar(World.BoardData, SizeOf(World.BoardData), 0);
	FillChar(World.BoardLen, SizeOf(World.BoardLen), 0);
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	FillChar(scriptData, SizeOf(scriptData), 'S');
	FillChar(template, SizeOf(template), 0);
	template.Data := @scriptData[1];
	template.DataLen := SizeOf(scriptData);
	template.DataPos := 19;
	Board.Tiles[20][10].Element := E_EMPTY;
	Board.Tiles[20][10].Color := $35;

	available := MaxAvail;
	Assign(output, 'OOMADD.OUT');
	Rewrite(output);
	WriteLn(output, 'PRE ', available, ' ', Board.StatCount, ' ',
		template.DataLen, ' ', Board.Tiles[20][10].Element, ' ',
		Board.Tiles[20][10].Color);
	Close(output);
	if available <= template.DataLen then Halt(2);
	reserveSize := available - HeapSlack;
	GetMem(heapReserve, reserveSize);
	{ The original AddStat must halt with runtime error 203 at this GetMem. }
	AddStat(20, 10, E_OBJECT, $2C, 1, template);

	Assign(output, 'OOMRET.OUT');
	Rewrite(output);
	WriteLn(output, 'UNEXPECTED RETURN ', Board.StatCount, ' ',
		Board.Tiles[20][10].Element, ' ', Board.Tiles[20][10].Color);
	Close(output);
end.

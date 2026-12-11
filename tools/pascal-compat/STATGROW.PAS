program StatHeapGrowthProbe;
uses Crt, Video, GameVars, Game;
type
	TByteArray = array[0..254] of Byte;
	PByteArray = ^TByteArray;
const
	ScriptLength = 120;
var
	output: text;
	i, statId, byteIndex: integer;
	template: TStat;
	scriptA, scriptB: string[255];
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
procedure WriteStat(var target: text; id: integer);
var
	index: integer;
	value: PByteArray;
begin
	Write(target, ' ', id, ' ', Board.Stats[id].X, ' ', Board.Stats[id].Y,
		' ', Board.Stats[id].Cycle, ' ', Board.Stats[id].DataLen,
		' ', Board.Stats[id].DataPos);
	value := PByteArray(Board.Stats[id].Data);
	for index := 0 to ScriptLength - 1 do begin
		Write(target, ' ', value^[index]);
	end;
end;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	scriptA := '';
	scriptB := '';
	for i := 1 to ScriptLength do begin
		scriptA := scriptA + Chr((i * 37 + 11) mod 256);
		scriptB := scriptB + Chr((i * 53 + 19) mod 256);
	end;

	WorldCreate;
	FillChar(template, SizeOf(template), 0);
	template.Data := @scriptA;
	template.DataLen := ScriptLength;
	AddStat(12, 10, E_OBJECT, $2B, 4, template);

	template.Data := @scriptB;
	AddStat(13, 10, E_OBJECT, $3C, 5, template);

	{ The third AddStat copies its template from the first heap-backed stat.
	  The cumulative 360-byte data allocation crosses LibZoo's 256-byte
	  initial capacity during this copy. }
	template := Board.Stats[1];
	AddStat(14, 10, E_OBJECT, $4D, 6, template);

	Assign(output, 'STATGROW.OUT');
	Rewrite(output);
	Write(output, 'stat-heap-growth ', Board.StatCount);
	for statId := 1 to 3 do WriteStat(output, statId);
	Write(output, ' ', Ord(Board.Stats[1].Data = Board.Stats[2].Data),
		' ', Ord(Board.Stats[1].Data = Board.Stats[3].Data),
		' ', Ord(Board.Stats[2].Data = Board.Stats[3].Data));
	WriteLn(output);
	Close(output);
	Dispose(IoTmpBuf);
end.

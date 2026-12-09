program WorldCreateStringTailProbe;
uses Crt, Video, GameVars, Game, Elements;
type
	TShortStringBytes = array[0 .. 20] of byte;
var
	outputFile: text;
	i, j: integer;
	nameBytes, flagBytes: TShortStringBytes;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	nameBytes[0] := 20;
	for j := 1 to 20 do
		nameBytes[j] := 64 + j;
	Move(nameBytes, World.Info.Name, SizeOf(World.Info.Name));
	for i := 1 to MAX_FLAG do begin
		flagBytes[0] := 20;
		for j := 1 to 20 do
			flagBytes[j] := 64 + i;
		Move(flagBytes, World.Info.Flags[i], SizeOf(World.Info.Flags[i]));
	end;
	WorldCreate;
	Assign(outputFile, 'WCSSTR.OUT');
	Rewrite(outputFile);
	Move(World.Info.Name, nameBytes, SizeOf(World.Info.Name));
	for j := 0 to 20 do
		Write(outputFile, Ord(nameBytes[j]), ' ');
	for i := 1 to MAX_FLAG do begin
		Move(World.Info.Flags[i], flagBytes, SizeOf(World.Info.Flags[i]));
		for j := 0 to 20 do
			Write(outputFile, Ord(flagBytes[j]), ' ');
	end;
	WriteLn(outputFile);
	Close(outputFile);
end.

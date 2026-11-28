program SoundDrumRandomProbe;
uses Sounds;
var
	output: text;
	i: integer;

procedure WriteDrum(labelText: string; drumIndex: integer);
var
	dataIndex: integer;
begin
	Write(output, labelText, ' ', SoundDrumTable[drumIndex].Len);
	for dataIndex := 1 to SoundDrumTable[drumIndex].Len do
		Write(output, ' ', SoundDrumTable[drumIndex].Data[dataIndex]);
	if drumIndex = 5 then
		Write(output, ' unused16 ', SoundDrumTable[drumIndex].Data[16]);
	WriteLn(output);
end;

begin
	Assign(output, 'DRUMRNG.OUT');
	Rewrite(output);
	WriteDrum('drum-4', 4);
	WriteDrum('drum-5', 5);
	WriteDrum('drum-8', 8);
	WriteDrum('drum-9', 9);
	WriteLn(output, 'random-calls 50');
	WriteLn(output, 'randseed ', (RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF));
	Close(output);
end.

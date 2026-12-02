program BindZeroLengthRemoveProbe;
uses Crt, Video, GameVars, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
type
	PByte = ^Byte;
const
	zeroSource: char = 'X';
	positiveSource: char = 'Q';
	replacementR: char = 'R';
	replacementS: char = 'S';
var
	output: text;
	template: TStat;
	zeroData, positiveData, replacementRData: pointer;
	scenario: string[1];
procedure OutValue(value: integer);
begin
	Write(output, ' ', value);
end;
procedure Setup;
begin
	WorldCreate;
	BoardCreate;
	FillChar(template, SizeOf(template), 0);
	template.Data := @zeroSource;
	template.DataLen := 0;
	AddStat(10, 10, E_OBJECT, $0F, 4, template);
	zeroData := Board.Stats[1].Data;
	template.Data := @positiveSource;
	template.DataLen := 1;
	AddStat(11, 10, E_OBJECT, $0F, 4, template);
	positiveData := Board.Stats[2].Data;
	CurrentStatTicked := 2;
	if (Board.StatCount <> 2) or (zeroData = nil) or (positiveData = nil) or
		(zeroData <> positiveData) then RunError(251);
end;
procedure RunZeroFirst;
begin
	Setup;
	Write(output, 'ZERO 1');
	OutValue(Board.StatCount);
	OutValue(Board.Stats[1].DataLen);
	OutValue(Board.Stats[2].DataLen);
	OutValue(Ord(zeroData <> nil));
	OutValue(Ord(zeroData = positiveData));
	OutValue(Ord(PByte(positiveData)^));
	RemoveStat(1);
	OutValue(Board.StatCount);
	OutValue(CurrentStatTicked);
	OutValue(Board.Stats[1].DataLen);
	OutValue(Ord(Board.Stats[1].Data = zeroData));
	OutValue(Ord(PByte(Board.Stats[1].Data)^));
	template.Data := @replacementR;
	template.DataLen := 1;
	AddStat(12, 10, E_OBJECT, $0F, 4, template);
	OutValue(Board.StatCount);
	OutValue(Ord(Board.Stats[1].Data = zeroData));
	OutValue(Ord(Board.Stats[2].Data = zeroData));
	OutValue(Ord(PByte(Board.Stats[1].Data)^));
	OutValue(Ord(PByte(Board.Stats[2].Data)^));
	WriteLn(output);
end;
procedure RunPositiveFirst;
begin
	Setup;
	Write(output, 'POSITIVE 2');
	OutValue(Board.StatCount);
	OutValue(Board.Stats[1].DataLen);
	OutValue(Board.Stats[2].DataLen);
	OutValue(Ord(zeroData <> nil));
	OutValue(Ord(zeroData = positiveData));
	OutValue(Ord(PByte(positiveData)^));
	RemoveStat(2);
	OutValue(Board.StatCount);
	OutValue(CurrentStatTicked);
	OutValue(Board.Stats[1].DataLen);
	OutValue(Ord(Board.Stats[1].Data = zeroData));
	OutValue(Ord(PByte(Board.Stats[1].Data)^));
	template.Data := @replacementR;
	template.DataLen := 1;
	AddStat(12, 10, E_OBJECT, $0F, 4, template);
	replacementRData := Board.Stats[2].Data;
	OutValue(Board.StatCount);
	OutValue(Ord(Board.Stats[1].Data = zeroData));
	OutValue(Ord(replacementRData = zeroData));
	OutValue(Ord(PByte(Board.Stats[1].Data)^));
	OutValue(Ord(PByte(replacementRData)^));
	RemoveStat(1);
	OutValue(Board.StatCount);
	OutValue(CurrentStatTicked);
	OutValue(Board.Stats[1].DataLen);
	OutValue(Ord(PByte(Board.Stats[1].Data)^));
	template.Data := @replacementS;
	template.DataLen := 1;
	AddStat(13, 10, E_OBJECT, $0F, 4, template);
	OutValue(Board.StatCount);
	OutValue(Ord(Board.Stats[1].Data = replacementRData));
	OutValue(Ord(Board.Stats[2].Data = zeroData));
	OutValue(Ord(PByte(Board.Stats[1].Data)^));
	OutValue(Ord(PByte(Board.Stats[2].Data)^));
	WriteLn(output);
end;
begin
	if (ParamCount <> 1) or ((ParamStr(1) <> 'Z') and (ParamStr(1) <> 'P')) then Halt(1);
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	scenario := ParamStr(1);
	if scenario = 'Z' then begin
		Assign(output, 'Z0RMZ.OUT');
		Rewrite(output);
		RunZeroFirst;
	end else begin
		Assign(output, 'Z0RMP.OUT');
		Rewrite(output);
		RunPositiveFirst;
	end;
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.

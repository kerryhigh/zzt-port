program OopCharCellProbe;
uses Crt, Video, GameVars, Oop, Game;
const
	MAX_CELL_WRITES = 2;
var
	caseId, errorCode, position: integer;
	script: string[255];
	outputFile: TString50;
	output: text;
	captureCellWrites: boolean;
	writeCount: integer;
	writeOverflow: boolean;
	writeX, writeY, writeColor, writeLength, writeCharacter: array[1..MAX_CELL_WRITES] of integer;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;

procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	if captureCellWrites and (x = 9) and (y = 9) then begin
		writeCount := writeCount + 1;
		if writeCount <= MAX_CELL_WRITES then begin
			writeX[writeCount] := x;
			writeY[writeCount] := y;
			writeColor[writeCount] := color;
			writeLength[writeCount] := Length(text);
			if Length(text) > 0 then
				writeCharacter[writeCount] := Ord(text[1])
			else
				writeCharacter[writeCount] := -1;
		end else
			writeOverflow := true;
	end;
end;
{$F-}

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	Val(ParamStr(1), caseId, errorCode);
	if (errorCode <> 0) or (caseId < 1) or (caseId > 8) then
		Halt(1);
	New(IoTmpBuf);
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 3;
	Board.Stats[1].P1 := $A5;
	Board.Stats[1].DataPos := 0;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $0F;
	case caseId of
		1: script := '#CHAR -32768 #CYCLE 5' + #13;
		2: script := '#CHAR -1 #CYCLE 5' + #13;
		3: script := '#CHAR 0 #CYCLE 5' + #13;
		4: script := '#CHAR 1 #CYCLE 5' + #13;
		5: script := '#CHAR 127 #CYCLE 5' + #13;
		6: script := '#CHAR 255 #CYCLE 5' + #13;
		7: script := '#CHAR 256 #CYCLE 5' + #13;
		8: script := '#CHAR 32767 #CYCLE 5' + #13;
	end;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	position := 0;
	writeCount := 0;
	writeOverflow := false;
	captureCellWrites := true;
	VideoWriteText := CaptureWrite;
	OopExecute(1, position, 'Char cell probe');
	VideoWriteText := QuietWrite;
	captureCellWrites := false;
	outputFile := 'OCHC00.OUT';
	outputFile[5] := Chr(Ord('0') + (caseId div 10));
	outputFile[6] := Chr(Ord('0') + (caseId mod 10));
	Assign(output, outputFile);
	Rewrite(output);
	Write(output, caseId, ' ', writeCount, ' ', Ord(writeOverflow));
	if writeCount > MAX_CELL_WRITES then
		writeCount := MAX_CELL_WRITES;
	for position := 1 to writeCount do
		Write(output, ' ', writeX[position], ' ', writeY[position], ' ', writeColor[position], ' ',
			writeLength[position], ' ', writeCharacter[position]);
	WriteLn(output);
	Close(output);
end.

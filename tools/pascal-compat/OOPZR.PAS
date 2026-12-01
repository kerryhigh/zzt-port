program OopZapRestoreProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	script: string[255];
	scriptBytes: array[0..127] of char;
	i, position: integer;

procedure WriteSnapshot(checkpointId: integer);
begin
	FillChar(scriptBytes, SizeOf(scriptBytes), 0);
	Move(Board.Stats[1].Data^, scriptBytes, Board.Stats[1].DataLen);
	Write(output, checkpointId, ' ', position, ' ', Board.Stats[1].DataPos, ' ',
		Board.Stats[1].DataLen);
	for i := 0 to Board.Stats[1].DataLen - 1 do
		Write(output, ' ', Ord(scriptBytes[i]));
	WriteLn(output);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 3;
	Board.Stats[1].DataPos := 0;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $0F;
	script := '#ZAP FOO' + #13 + '#IDLE' + #13 + ':FOO' + #13 + ':FOO' + #13 +
		#39 + 'FOO' + #13 + '#RESTORE FOO' + #13 + '#IDLE' + #13 + '#END' + #13;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	position := 0;
	Assign(output, 'OOPZR.OUT');
	Rewrite(output);
	OopExecute(1, position, 'ZAP/RESTORE probe');
	WriteSnapshot(1);
	OopExecute(1, position, 'ZAP/RESTORE probe');
	WriteSnapshot(2);
	Close(output);
	Dispose(IoTmpBuf);
end.

program OopFindStringBoundaryProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	script: string[64];
	sent: boolean;

procedure RunCase(caseId: integer; labelLine: string);
begin
	script := '#IDLE' + #13 + labelLine + #13;
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	Board.Stats[1].DataPos := 0;
	sent := OopSend(1, 'FOO', false);
	WriteLn(output, caseId, ' ', Ord(sent), ' ', Board.Stats[1].DataPos);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	GetMem(Board.Stats[1].Data, 64);
	Assign(output, 'OOPFND.OUT');
	Rewrite(output);
	RunCase(1, ':FOOBAR');
	RunCase(2, ':FOObar');
	RunCase(3, ':FOO_BAR');
	RunCase(4, ':FOO');
	Close(output);
	Dispose(IoTmpBuf);
end.

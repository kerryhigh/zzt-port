program OopRestartLabelProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
type
	TProbeScript = string[80];
var
	output: text;
	senderScript, targetScript: TProbeScript;
	sent: boolean;
	caseId, targetLock: integer;

procedure InstallScript(statId: integer; var source: TProbeScript);
begin
	GetMem(Board.Stats[statId].Data, Length(source));
	Move(source[1], Board.Stats[statId].Data^, Length(source));
	Board.Stats[statId].DataLen := Length(source);
end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	WorldCreate;
	Assign(output, 'OOPRSTR.OUT');
	Rewrite(output);
	for caseId := 1 to 2 do begin
		WorldCreate;
		Board.StatCount := 2;
		Board.Stats[1].DataPos := 0;
		Board.Stats[2].DataPos := 17;
		targetLock := 0;
		if caseId = 2 then targetLock := 1;
		Board.Stats[2].P2 := targetLock;
		senderScript := '@SENDER' + #13 + '#END' + #13;
		targetScript := '@VILLAIN' + #13 + '#END' + #13;
		InstallScript(1, senderScript);
		InstallScript(2, targetScript);
		sent := OopSend(1, 'VILLAIN:RESTART', false);
		WriteLn(output, caseId, ' ', Ord(sent), ' ', Board.Stats[1].DataPos,
			' ', Board.Stats[2].DataPos, ' ', Board.Stats[2].P2, ' ',
			Board.Stats[2].DataLen);
		FreeMem(Board.Stats[1].Data, Length(senderScript));
		FreeMem(Board.Stats[2].Data, Length(targetScript));
	end;
	Close(output);
	Dispose(IoTmpBuf);
end.

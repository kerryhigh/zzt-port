program EditorBoardInfoProbe;
{$M 49152,163840,655360}
uses Crt, Video, GameVars, Game, Editor;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	Board.Info.IsDark := false;
	Board.Info.MaxShots := 12;
	EditorLoop;
end.

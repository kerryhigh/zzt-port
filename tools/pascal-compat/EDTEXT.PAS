program EditorStatTextProbe;
uses Crt, Video, GameVars, Game, Input, Editor, TxtWind;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
begin
	VideoWriteText := QuietWrite;
	TextWindowInit(5, 3, 50, 18);
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	InputProbeSetEditorTape(KEY_ENTER + KEY_CTRL_Y + 'X' + KEY_ENTER + 'Y' + KEY_ESCAPE);
	EditorLoop;
end.

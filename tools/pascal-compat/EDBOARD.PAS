program EditorPassageBoardSelectionProbe;
uses Crt, Video, GameVars, Game, Input, Editor;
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
	WorldCreate;
	BoardCreate;
	World.BoardCount := 0;
	World.Info.CurrentBoard := 0;
	InputProbeSetEditorTape(KEY_ENTER + KEY_DOWN + KEY_ENTER);
	EditorLoop;
end.

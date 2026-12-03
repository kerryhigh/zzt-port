program EditorStatTextBranchProbe;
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
	InputProbeSetEditorTape(KEY_ENTER + KEY_RIGHT + KEY_INSERT + 'X' + KEY_INSERT +
		KEY_BACKSPACE + KEY_DELETE + KEY_LEFT + KEY_ENTER + KEY_DOWN + KEY_PAGE_DOWN +
		KEY_RIGHT + KEY_RIGHT + KEY_UP + 'A' + KEY_DOWN + KEY_PAGE_UP + KEY_PAGE_DOWN +
		KEY_LEFT + KEY_ENTER + KEY_UP + KEY_BACKSPACE + KEY_CTRL_Y + KEY_ESCAPE);
	EditorLoop;
end.

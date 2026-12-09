program WorldCreateMessageFlagsProbe;
uses Crt, Video, GameVars, Game, Elements;
var
	outputFile: text;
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
	MessageAmmoNotShown := false;
	MessageOutOfAmmoNotShown := false;
	MessageNoShootingNotShown := false;
	MessageTorchNotShown := false;
	MessageOutOfTorchesNotShown := false;
	MessageRoomNotDarkNotShown := false;
	MessageHintTorchNotShown := false;
	MessageForestNotShown := false;
	MessageFakeNotShown := false;
	MessageGemNotShown := false;
	MessageEnergizerNotShown := false;
	WorldCreate;
	Assign(outputFile, 'WCMFLAGS.OUT');
	Rewrite(outputFile);
	WriteLn(outputFile,
		Ord(MessageAmmoNotShown),
		Ord(MessageOutOfAmmoNotShown),
		Ord(MessageNoShootingNotShown),
		Ord(MessageTorchNotShown),
		Ord(MessageOutOfTorchesNotShown),
		Ord(MessageRoomNotDarkNotShown),
		Ord(MessageHintTorchNotShown),
		Ord(MessageForestNotShown),
		Ord(MessageFakeNotShown),
		Ord(MessageGemNotShown),
		Ord(MessageEnergizerNotShown));
	Close(outputFile);
end.

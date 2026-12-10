program PAUSERR;

uses Sounds, Game;

var
	F: Text;
	I: integer;

begin
	{ Restore the host DOS timer before the real two-second pause so this
	  direct call-site capture observes the queued event before sound ticks. }
	SoundUninstall;
	PauseOnError;

	Assign(F, 'PAUSERR.OUT');
	Rewrite(F);
	Write(F, 'state ', Ord(SoundEnabled),
		' ', Ord(SoundBlockQueueing),
		' ', SoundCurrentPriority,
		' ', Ord(SoundIsPlaying),
		' ', SoundBufferPos,
		' ', SoundDurationMultiplier,
		' ', SoundDurationCounter,
		' ', Length(SoundBuffer));
	for I := 1 to Length(SoundBuffer) do
		Write(F, ' ', Ord(SoundBuffer[I]));
	WriteLn(F);
	Close(F);
end.

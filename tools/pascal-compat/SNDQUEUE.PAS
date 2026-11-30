program SNDQUEUE;
uses Sounds;
var
	output: text;
	longBuffer: string;
	i: integer;

procedure QueueCase(name: string; enabled, blocked, playing: boolean;
		currentPriority, bufferPos, durationMultiplier, durationCounter: integer;
		existing, pattern: string; queuePriority: integer);
var
	i: integer;
begin
	SoundEnabled := enabled;
	SoundBlockQueueing := blocked;
	SoundIsPlaying := playing;
	SoundCurrentPriority := currentPriority;
	SoundBufferPos := bufferPos;
	SoundDurationMultiplier := durationMultiplier;
	SoundDurationCounter := durationCounter;
	SoundBuffer := existing;
	SoundQueue(queuePriority, pattern);
	Write(output, name, ' ', Ord(SoundEnabled), ' ', Ord(SoundBlockQueueing), ' ',
		SoundCurrentPriority, ' ', Ord(SoundIsPlaying), ' ', SoundBufferPos, ' ',
		SoundDurationMultiplier, ' ', SoundDurationCounter, ' ', Length(SoundBuffer));
	for i := 1 to Length(SoundBuffer) do Write(output, ' ', Ord(SoundBuffer[i]));
	WriteLn(output);
end;

procedure ClearCase(name: string; enabled, blocked, playing: boolean;
		currentPriority, bufferPos, durationMultiplier, durationCounter: integer;
		existing: string);
var
	i: integer;
begin
	SoundEnabled := enabled;
	SoundBlockQueueing := blocked;
	SoundIsPlaying := playing;
	SoundCurrentPriority := currentPriority;
	SoundBufferPos := bufferPos;
	SoundDurationMultiplier := durationMultiplier;
	SoundDurationCounter := durationCounter;
	SoundBuffer := existing;
	SoundClearQueue;
	Write(output, name, ' ', Ord(SoundEnabled), ' ', Ord(SoundBlockQueueing), ' ',
		SoundCurrentPriority, ' ', Ord(SoundIsPlaying), ' ', SoundBufferPos, ' ',
		SoundDurationMultiplier, ' ', SoundDurationCounter, ' ', Length(SoundBuffer));
	for i := 1 to Length(SoundBuffer) do Write(output, ' ', Ord(SoundBuffer[i]));
	WriteLn(output);
end;

begin
	Assign(output, 'SNDQUE.OUT');
	Rewrite(output);
	longBuffer := '';
	for i := 0 to 254 do longBuffer := longBuffer + Chr((i mod 251) + 1);
	{ Restore the prior DOS timer vector so the probe controls queue state without ISR races. }
	SoundUninstall;

	QueueCase('blocked_idle', true, true, false, 8, 2, 4, 7,
		'old', #16#1, 10);
	QueueCase('idle_minus1', true, false, false, 5, 2, 3, 37,
		'old', #16#1, -1);
	QueueCase('equal_preempt', true, false, true, 3, 2, 2, 9,
		'abc', 'NEW', 3);
	QueueCase('higher_preempt', true, false, true, 3, 2, 2, 9,
		'abc', 'NEW', 4);
	QueueCase('lower_reject', true, false, true, 3, 2, 2, 9,
		'abc', 'NEW', 2);
	QueueCase('append_trim', true, false, true, -1, 3, 5, 37,
		'ABCDE', 'XY', -1);
	QueueCase('append_254', true, false, true, -1, 3, 6, 38,
		longBuffer, 'Z', -1);
	QueueCase('append_255_block', true, false, true, -1, 2, 7, 39,
		longBuffer, 'Z', -1);
	QueueCase('negative_append', true, false, true, -5, 2, 8, 22,
		'abc', 'Z', -2);
	QueueCase('minus1_overrides_priority', true, false, true, 10, 1, 9, 2,
		'abc', 'Z', -1);
	QueueCase('idle_minus2', true, false, false, 5, 1, 10, 41,
		'old', #16#1, -2);
	QueueCase('disabled_empty_append', false, false, true, -1, 2, 11, 17,
		'abc', '', -1);

	ClearCase('clear_active', true, false, true, 6, 3, 7, 19,
		'ABCDE');
	ClearCase('clear_disabled_blocked', false, true, true, -1, 5, 255, 0,
		'XYZ');
	ClearCase('clear_empty_stale', true, false, false, -7, 254, 255, 200,
		'');
	ClearCase('clear_stale_cursor', true, true, false, 10, 32767, 33, 128,
		'ABC');
	Close(output);
end.

# After building, render from a clean checkout on a branch named "main":
#   vhs assets/mysh-demo.tape

Output assets/mysh_16_9.gif

Set Shell "bash"
Set FontSize 20
Set Width 1280
Set Height 720
Set Padding 28
Set BorderRadius 12
Set WindowBar "Colorful"
Set Theme "IR_Black"
Set Framerate 15
Set TypingSpeed 55ms

Type@1ms "clear && mkdir -p /tmp/mysh-vhs-home && : > /tmp/mysh-vhs-home/.mysh_history && HOME=/tmp/mysh-vhs-home ./shell"
Enter
Sleep 1s

Type "ls"
Enter
Sleep 1s

Type "export NAME=mysh"
Enter
Sleep 500ms
Type "echo 'Willkommen bei $NAME!'"
Enter
Sleep 1s

Type "echo 'Pipes verbinden Befehle' | tr '[:lower:]' '[:upper:]'"
Enter
Sleep 1s

Type "history"
Enter
Sleep 700ms
Up 4
Sleep 500ms
Enter
Sleep 2s

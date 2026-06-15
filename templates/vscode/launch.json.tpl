{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Python: 현재 파일 실행",
      "type": "debugpy",
      "request": "launch",
      "program": "${file}",
      "console": "integratedTerminal"
    },
    {
      "name": "Python: main.py 실행",
      "type": "debugpy",
      "request": "launch",
      "program": "${workspaceFolder}/main.py",
      "console": "integratedTerminal"
    },
    {
      "name": "Python: main.py < input.txt",
      "type": "debugpy",
      "request": "launch",
      "program": "${workspaceFolder}/scripts/debug_stdin.py",
      "console": "integratedTerminal"
    }
  ]
}

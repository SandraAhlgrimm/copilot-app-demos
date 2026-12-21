# Ring Toss

The starting point for the Ring Toss build. Run `python server.py` and open
`http://127.0.0.1:4175`. At this point the app displays a placeholder.

## Troubleshooting

If `python server.py` fails with "Address already in use", another process is
holding port 4175. Find and stop it:

- Windows: `netstat -ano | findstr :4175`, then `taskkill /PID <pid>`
- macOS or Linux: `lsof -i :4175`, then `kill <pid>`

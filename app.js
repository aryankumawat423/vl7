const express = require('express');
const app = express();
const port = 8080;

// Change this text for the "green" version later
const version = "Blue Version";

app.get('/', (req, res) => {
  res.send(`<h1>Hello from the ${version}!</h1>`);
});

app.listen(port, () => {
  console.log(`App listening at http://localhost:${port}`);
});
const { app, store } = require('./src/app');

const port = process.env.PORT || 3000;

store.initialize();
app.listen(port, () => {
  console.log(`Student backend running on http://localhost:${port}`);
});

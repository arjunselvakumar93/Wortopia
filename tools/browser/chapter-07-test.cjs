require('./chapter-02-test.cjs')(7).catch(error => {
  console.error(error);
  process.exitCode = 1;
});

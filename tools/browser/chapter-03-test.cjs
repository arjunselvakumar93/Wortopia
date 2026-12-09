require('./chapter-02-test.cjs')(3).catch(error => {
  console.error(error);
  process.exitCode = 1;
});

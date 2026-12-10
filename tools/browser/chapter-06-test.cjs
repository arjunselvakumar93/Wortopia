require('./chapter-02-test.cjs')(6).catch(error => {
  console.error(error);
  process.exitCode = 1;
});

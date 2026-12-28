require('./chapter-02-test.cjs')(4).catch(error => {
  console.error(error);
  process.exitCode = 1;
});

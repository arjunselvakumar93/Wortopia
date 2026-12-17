require('./chapter-02-test.cjs')(5).catch(error => {
  console.error(error);
  process.exitCode = 1;
});

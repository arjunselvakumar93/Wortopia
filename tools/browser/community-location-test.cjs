const visitRooms = require('./public-service-test.cjs');

const locations = [
  {id:'library',entry:[-30,8],center:462,exitZ:8.25,objects:25,word:'das Buch',at:[468.2,3.1]},
  {id:'town_hall',entry:[-28,-2],center:554,exitZ:8.25,objects:25,word:'die Welt',at:[554,0]},
  {id:'clothing_shop',entry:[22,14],center:600,exitZ:9.8,objects:40,word:'die Schuhe',at:[600,4.65]},
  {id:'workplace',entry:[-22,14],center:646,exitZ:8.25,objects:35,word:'der Computer',at:[642.9,6.2]},
  {id:'park',entry:[-12,-14],center:738,exitZ:9.8,objects:40,word:'der Fußball',at:[738,-7.75],path:[[738,0]]},
  {id:'apartment_learning',startRoom:'home',position:[66,0,-2.8],entryId:'apartment_learning',center:140,exitZ:11,exitId:'exit_apartment_learning',exitRoom:'home',objects:95,word:'die Butter',at:[135.8,6]},
];

require('./chapter-02-test.cjs')(1,context=>visitRooms(context,locations)).catch(error=>{console.error(error);process.exitCode=1;});

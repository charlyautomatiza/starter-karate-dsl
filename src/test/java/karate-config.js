function fn() {
  var baseUrl = karate.properties['starter.baseUrl'];
  // Never fall back to a public server. Java runners supply the ephemeral loopback URL.
  if (!baseUrl || !/^http:\/\/127\.0\.0\.1:\d+$/.test(baseUrl)) {
    throw new Error('Start the local fixture through ExamplesTest, UsersRunner or UsersGqlRunner.');
  }
  karate.configure('connectTimeout', 5000);
  karate.configure('readTimeout', 5000);
  karate.configure('logging', { pretty: true, console: 'warn' });
  return { env: karate.env || 'local', baseUrl: baseUrl };
}

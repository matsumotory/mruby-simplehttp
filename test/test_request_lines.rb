# The lines of a request, which SimpleHttp checks before it connects. No
# server is needed.

def request_header(method, path, req)
  http = SimpleHttp.new('http', '127.0.0.1', 1)
  http.instance_variable_get(:@uri)[:path] = path
  http.create_request_header(method, req)
end

assert 'SimpleHttp#create_request_header' do
  assert_equal "GET /a/b?c=d HTTP/1.0\r\nAccept: */*\r\nConnection: close\r\nHost: 127.0.0.1\r\nX-user: bob: \"a\"\r\n\r\n",
               request_header('GET', '/a/b?c=d', { 'X-User' => 'bob: "a"' })
  assert_equal "POST /a HTTP/1.0\r\nAccept: */*\r\nConnection: close\r\nContent-Length: 6\r\nHost: 127.0.0.1\r\n\r\na\r\nb\0c",
               request_header('POST', '/a', { 'Body' => "a\r\nb\0c" })
end

assert 'SimpleHttp#request with a CR, an LF or a NUL in a line of the request' do
  # nothing listens on port 1: an attempt to connect would raise another exception
  http = SimpleHttp.new('http', '127.0.0.1', 1)
  ["a\r\nX-Added: 1", "a\rb", "a\nX-Added: 1", "a\0b"].each do |value|
    assert_raise(ArgumentError) { http.get(value) }
    assert_raise(ArgumentError) { http.post(value, { 'Body' => 'a' }) }
    assert_raise(ArgumentError) { http.request(value, '/', nil) }
    assert_raise(ArgumentError) { http.get('/', { 'X-User' => value }) }
    assert_raise(ArgumentError) { http.get('/', { 'X-User' => ['a', value].join(', ') }) }
    assert_raise(ArgumentError) { http.get('/', { value => '1' }) }
  end
end

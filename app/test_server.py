import threading
import unittest
from http.server import ThreadingHTTPServer
from urllib.request import urlopen
from urllib.error import HTTPError
from server import Handler

class ApiTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(('127.0.0.1', 0), Handler)
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()
        cls.url = f'http://127.0.0.1:{cls.server.server_port}'

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()
        cls.thread.join()

    def test_health(self):
        for path in ('/healthz', '/readyz', '/'):
            with urlopen(self.url + path, timeout=3) as response:
                self.assertEqual(response.status, 200)

    def test_metrics_and_errors(self):
        for path, status in (('/error', 503), ('/missing', 404)):
            with self.assertRaises(HTTPError) as error:
                urlopen(self.url + path, timeout=3)
            self.assertEqual(error.exception.code, status)
            error.exception.close()
        with urlopen(self.url + '/metrics', timeout=3) as response:
            self.assertIn(b'lab_http_requests_total{status="503"} 1', response.read())

if __name__ == '__main__':
    unittest.main()

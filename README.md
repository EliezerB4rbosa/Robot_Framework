# Robot_Framework — API Tests

Automated API tests written in Python with **Robot Framework** and **RequestsLibrary**.
The tests run against the public [JSONPlaceholder](https://jsonplaceholder.typicode.com) API, so no credentials are needed.

## Technologies

- Python 3.x
- Robot Framework
- RequestsLibrary

## Prerequisites

- Python 3.8 or newer installed and available in the PATH

## Installation

```bash
python -m pip install -r requirements.txt
```

## Running the tests

```bash
robot --outputdir results tests/api_jsonplaceholder.robot
```

After the run, open these files in the `results` folder:

- `report.html`: summary of the test run
- `log.html`: step-by-step details of each request and response
- `output.xml`: raw results for CI tools

## Test cases

| Test | Method | Endpoint | Expected result |
|---|---|---|---|
| Consultar lista de posts | GET | `/posts` | 200, non-empty list with `id`, `title`, `body`, `userId` |
| Consultar post por id | GET | `/posts/1` | 200, returned `id` matches the request |
| Criar um novo post | POST | `/posts` | 201, returned `title` and a generated `id` |
| Atualizar um post existente | PUT | `/posts/1` | 200, updated `title` and same `id` |
| Excluir um post | DELETE | `/posts/1` | 200 |
| Consultar post que nao existe | GET | `/posts/99999` | 404 |

## Project structure

```
Robot_Framework/
├── tests/
│   └── api_jsonplaceholder.robot
├── requirements.txt
├── .gitignore
└── README.md
```

## Notes

- The tests use a public API for practice. Its data is fake, and the POST, PUT and DELETE calls are simulated, so the server does not really change.
- To test your own API, change `${BASE_URL}` in the `*** Variables ***` section.

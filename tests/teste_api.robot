*** Settings ***
# Biblioteca que faz as chamadas HTTP (GET, POST, PUT, DELETE).
Library    RequestsLibrary
# Biblioteca para trabalhar com dicionários e listas da resposta JSON.
Library    Collections

# Endereço base da API de exemplo (JSONPlaceholder, API pública de testes).
# Todas as rotas abaixo são relativas a este endereço.
*** Variables ***
${BASE_URL}          https://jsonplaceholder.typicode.com
${ID_EXISTENTE}      1
${ID_INEXISTENTE}    99999

*** Test Cases ***
# Cada caso de teste é independente: abre a sessão, chama a API e valida a resposta.

Consultar lista de posts
    [Documentation]    GET /posts deve retornar 200 e uma lista com pelo menos um item.
    Abrir sessao da API
    ${resposta}=    GET On Session    api    /posts    expected_status=200
    # O corpo vem como lista de dicionários Python.
    ${quantidade}=    Get Length    ${resposta.json()}
    Should Be True    ${quantidade} > 0
    # Confere que o primeiro item tem os campos esperados do contrato.
    ${primeiro}=    Get From List    ${resposta.json()}    0
    Dictionary Should Contain Key    ${primeiro}    id
    Dictionary Should Contain Key    ${primeiro}    title
    Dictionary Should Contain Key    ${primeiro}    body
    Dictionary Should Contain Key    ${primeiro}    userId
    [Teardown]    Delete All Sessions

Consultar post por id
    [Documentation]    GET /posts/1 deve retornar o post com o id solicitado.
    Abrir sessao da API
    ${resposta}=    GET On Session    api    /posts/${ID_EXISTENTE}    expected_status=200
    Should Be Equal As Integers    ${resposta.json()}[id]    ${ID_EXISTENTE}
    Should Not Be Empty    ${resposta.json()}[title]
    [Teardown]    Delete All Sessions

Criar um novo post
    [Documentation]    POST /posts deve aceitar o corpo JSON e devolver 201 com o id gerado.
    Abrir sessao da API
    # Monta o JSON enviado no corpo da requisição.
    ${corpo}=    Create Dictionary
    ...    title=Teste Robot Framework
    ...    body=Comentarios explicam cada passo deste teste.
    ...    userId=${1}
    # headers= define o Content-Type para a API interpretar o corpo como JSON.
    ${resposta}=    POST On Session
    ...    api
    ...    /posts
    ...    json=${corpo}
    ...    expected_status=201
    Should Be Equal As Strings    ${resposta.json()}[title]    Teste Robot Framework
    Dictionary Should Contain Key    ${resposta.json()}    id
    [Teardown]    Delete All Sessions

Atualizar um post existente
    [Documentation]    PUT /posts/1 deve devolver 200 e o título enviado.
    Abrir sessao da API
    ${corpo}=    Create Dictionary
    ...    id=${ID_EXISTENTE}
    ...    title=Titulo atualizado
    ...    body=Corpo atualizado pelo teste
    ...    userId=${1}
    ${resposta}=    PUT On Session
    ...    api
    ...    /posts/${ID_EXISTENTE}
    ...    json=${corpo}
    ...    expected_status=200
    Should Be Equal As Strings    ${resposta.json()}[title]    Titulo atualizado
    Should Be Equal As Integers    ${resposta.json()}[id]    ${ID_EXISTENTE}
    [Teardown]    Delete All Sessions

Excluir um post
    [Documentation]    DELETE /posts/1 deve responder 200.
    Abrir sessao da API
    DELETE On Session    api    /posts/${ID_EXISTENTE}    expected_status=200
    [Teardown]    Delete All Sessions

Consultar post que nao existe
    [Documentation]    GET de um id inexistente deve responder 404.
    Abrir sessao da API
    # expected_status=404 faz o teste passar somente se a API recusar o recurso.
    GET On Session    api    /posts/${ID_INEXISTENTE}    expected_status=404
    [Teardown]    Delete All Sessions

*** Keywords ***
Abrir sessao da API
    [Documentation]    Cria uma sessão nomeada "api" apontando para ${BASE_URL}.
    # O alias "api" é o nome usado depois em GET/POST/PUT/DELETE On Session.
    Create Session    api    ${BASE_URL}    verify=${True}

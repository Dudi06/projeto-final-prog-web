# projeto-final-prog-web


## :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

##                      PARA O PROFESSOR LEONARDO

## Project setup
```
npm install
```
## Setup SpringBoot

Navigate to the `api/web_final` folder and run Spring Boot:

```bash
cd api/web-final
./mvnw spring-boot:run
```

## Setup Vue.js

Open another terminal and run Vue.js:
```bash
npm run serve
```

## FILTROS PARA O ADMINISTRADOR

Para os filtros funcionarem é necessário que o senhor informe os seguintes tipos de cards na hora do cadastro:

Monster -> cards de monstro
Spell   -> cards de magia
Trap    -> cards de armadilha
Skill   -> cards de skill
Token   -> cards de token

A não utilização desses nomes no momento do cadastro impossibilida a busca por filtro: 
veja em `services/produtos.js`

## :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

### Compiles and minifies for production
```
npm run build
```

### Lints and fixes files
```
npm run lint
```

### Customize configuration
See [Configuration Reference](https://cli.vuejs.org/config/).

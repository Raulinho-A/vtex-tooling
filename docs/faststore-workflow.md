FastStore + Headless CMS — Workflow Real de Desarrollo



#### 1\. Concepto base (arquitectura)



FastStore es headless. Hay dos capas separadas:



* CMS (VTEX Admin)

  * Guarda contenido: páginas, secciones, data
  * Maneja versiones draft / published



* Código (repo + WebOps)

  * Componentes React
  * Registry de secciones



Regla clave:

yarn cms-sync (o faststore cms-sync) sincroniza schemas (estructura)

commit + push (a la rama deployada) sincroniza código front (componentes)



#### 2\. Flujo para crear una sección



Paso 1 — Crear componente

* Crear componente React en src/components
* Exportarlo en el registry correspondiente (index.tsx - Debe ser .tsx, no .ts)



Paso 2 — Definir schema

* Agregar sección en cms/faststore/sections.json



Paso 3 — Sincronizar CMS

Aquí estamos enviando la estructura de la sección al CMS.



`yarn cms-sync (o faststore cms-sync)`



Esto registra la sección en el CMS y permite usarla en Admin



Nota: si el comando falla, es posible que no esté instalado el plugin (vtex plugins install cms)



#### 3\. Uso en CMS (Admin)



1. Ir a FastStore CMS
2. Agregar la nueva sección a la página
3. Establecer contenido



Estado posible:



* draft → en edición
* published → versión activa



#### 4\. Cómo renderizar componentes



##### 4.1 Localhost (yarn dev)



Por defecto, consume versión published del CMS. Eso implica que los cambios en draft no se verán automáticamente.



Para ver draft se tiene que añadir /api/preview/?contentType={contentType}\&documentId={documentId}\&versionId={versionId}

Ej. http://localhost:3000/api/preview?contentType=home\&documentId=1cbabf8a-1181-41f4-985a-bec36abb0b9a\&versionId=fb6198bf-4485-4352-8ffc-093ee6bdb574



Esto activa preview mode en local, permitiendo renderizar contenido en estado draft.



\---



###### Cómo obtener los parámetros

1. Ir al CMS
2. Hacer clic en Preview sobre una versión draft



Esto abrirá una URL como:

https://<account>.vtex.app/api/preview?contentType={contentType}\&documentId={documentId}\&versionId={versionId}



Importante:



* Esa URL redirige automáticamente
* El query se pierde al terminar de cargar



Solución práctica:



* copiar la URL antes de que redireccione (o cancelar la carga rápidamente)
* luego usarla en localhost





##### 4.2 Entorno remoto (<account>.vtex.app)



Renderiza:

* contenido del CMS (draft o published)
* PERO usando código desplegado en WebOps



Regla crítica: Si el CMS tiene una sección nueva pero el repositorio remoto no tiene su componente → "<Component> not found" en consola de DevTools.

Ej. FeatureHighlights not found. Add a new component for this section or remove it from the CMS



Para ello, es necesario commitear en una rama desplegada, y pushear al repositorio.



#### 5\. WebOps (deploy)



Flujo:



(Desde una rama configurada para deploy, normalmente main)



git add .

git commit -m "feat: nueva seccion"

git push



Resultado:



* WebOps builda el proyecto
* genera deploy
* el entorno remoto ahora conoce el componente



#### 6\. Flujo recomendado de desarrollo



Desarrollo local (rápido)

* definir sección
* crear componente
* cms-sync
* configurar contenido en CMS
* usar preview mode
* validar UI





Validación remota

* commit + push
* esperar deploy
* validar en entorno remoto



#### 7\. Problemas comunes



##### 1\. "<Component> not found."



Causa:



* CMS tiene sección
* código remoto no tiene el componente



Solución:



* commit + push de tu código del componente



##### 2\. No aparece sección en localhost:<PUERTO>



Causa:



* localhost sin preview mode muestra versión published del CMS
* sección está en draft



Solución:



* usar preview mode (solo así verás la versión draft)



##### 3\. cms-sync falla



vtex plugins install cms


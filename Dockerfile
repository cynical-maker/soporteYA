# ---------- Etapa 1: compilar con el JDK y Maven ----------
FROM eclipse-temurin:21-jdk AS compilacion

WORKDIR /app

# Copiar archivos de Maven
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./

# Descargar dependencias
RUN chmod +x mvnw && ./mvnw -q dependency:go-offline

# Copiar código fuente
COPY src/ src/

# Compilar aplicación
RUN ./mvnw -q -DskipTests package


# ---------- Etapa 2: ejecutar con el JRE ----------
FROM eclipse-temurin:21-jre

WORKDIR /app

# Crear usuario sin privilegios de root
RUN useradd --system --uid 1001 soporteya

# Copiar JAR generado
COPY --from=compilacion /app/target/*.jar app.jar

# Ejecutar como usuario no root
USER soporteya

# Perfil de producción
ENV SPRING_PROFILES_ACTIVE=prod

# Puerto de Spring Boot
EXPOSE 8080

# Ejecutar aplicación
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]

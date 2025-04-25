# Projeto-Integrador

Este projeto tem como objetivo desenvolver uma aplicação móvel multiplataforma em Flutter para auxiliar o utilizador a criar e manter cadeias de hábitos, reforçando comportamentos saudáveis ou produtivos através de notificações diárias e visualização de progresso.

## Objetivos
- Permitir criar, editar e eliminar hábitos com título, ícone, cor e descrição.
- Definir frequências: diária, dias específicos da semana ou intervalos de horas.
- Enviar lembretes por push notifications (FCM) e notificações locais nos horários configurados.
- Registar a conclusão dos hábitos diretamente da notificação ou manualmente na app.
- Exibir progresso mensal em calendário e estatísticas (streak atual, streak mais longo e percentagem de conclusão).
- Assegurar funcionamento offline básico e sincronização com Firestore para backup e restauro.

## Tecnologias
- Flutter & Dart
- Firebase Auth (autenticação) e Cloud Firestore (persistência)
- Firebase Cloud Messaging e flutter_local_notifications (notificações)
- table_calendar (vista de calendário) e percent_indicator (gráficos)
- Gestão de estado: Provider, Riverpod ou BLoC

## Coaching Conversacional e Feedback Personalizado
Para enriquecer a experiência, integramos um LLM que age como coach pessoal:

O que faz:
- Conversa e motiva o utilizador.
- Sugere ajustes de metas e responde a dúvidas, por exemplo: “Por que não consigo manter o hábito de acordar cedo?”.

Como funciona:

- Recolhe o histórico dos hábitos (últimos 7–30 dias) para dar contexto.
- Constrói prompts que incluem: histórico de hábitos + objetivo do utilizador + pergunta.
- Gera respostas num tom motivacional, com dicas práticas e personalizadas.

## Participantes

- Lourenço Correia nº 60983
- Diogo Piçarra nº 60589
- Catarina Valério nº 58546
- Rodrigo Pereira nº 60608


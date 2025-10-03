package handler

type HandlerResponse struct {
	Data    any    `json:"data"`
	Message string `json:"message"`
}

func NewResponse(data any, message string) HandlerResponse {
	return HandlerResponse{
		Data:    data,
		Message: message,
	}
}

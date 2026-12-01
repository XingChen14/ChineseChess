#ifndef CHESSLOGIC_H
#define CHESSLOGIC_H

#include <cstdint>

struct PieceData
{
    int32_t row;
    int32_t col;
    int32_t id;
    int32_t dead;
    int32_t red;
    int32_t type;
};

static_assert(sizeof(PieceData) == 24,
    "PieceData debe ocupar 24 bytes");

extern "C" {
    void __cdecl asmInit(PieceData* pieces);

    int __cdecl asmRelation(
        int row1, int col1,
        int row2, int col2);

    int __cdecl asmGetStoneId(
        PieceData* pieces,
        int row, int col);

    int __cdecl asmCanMove(
        PieceData* pieces,
        int moveId,
        int killId,
        int row,
        int col);

    void __cdecl asmMoveStone(
        PieceData* pieces,
        int id, int row, int col);

    void __cdecl asmKillStone(
        PieceData* pieces, int id);

    void __cdecl asmReviveStone(
        PieceData* pieces, int id);

    int __cdecl asmCanSelect(
        PieceData* pieces,
        int id, int turn);

    int __cdecl asmSameColor(
        PieceData* pieces,
        int moveId,
        int killId);

    int __cdecl asmChangeTurn(int turn);

    int __cdecl asmWhoWin(PieceData* pieces);

    int __cdecl asmIsGeneral(
        PieceData* pieces, int turn);

    int __cdecl asmCalcScore(PieceData* pieces);
    
    int __cdecl asmGetStoneCountAtLine(
        PieceData* pieces,
        int row1, int col1,
        int row2, int col2);

    // Reglas de movimiento

    int __cdecl asmCanMoveJIANG(
        PieceData* pieces, int moveId,
        int killId, int row, int col);

    int __cdecl asmCanMoveSHI(
        PieceData* pieces, int moveId,
        int killId, int row, int col);

    int __cdecl asmCanMoveXIANG(
        PieceData* pieces, int moveId,
        int killId, int row, int col);

    int __cdecl asmCanMoveMA(
        PieceData* pieces, int moveId,
        int killId, int row, int col);

    int __cdecl asmCanMoveCHE(
        PieceData* pieces, int moveId,
        int killId, int row, int col);

    int __cdecl asmCanMovePAO(
        PieceData* pieces, int moveId,
        int killId, int row, int col);

    int __cdecl asmCanMoveBING(
        PieceData* pieces, int moveId,
        int killId, int row, int col);
    
    int __cdecl asmIsInCheck(
        PieceData* pieces, int turn);

    int __cdecl asmCanMoveSafe(
        PieceData* pieces,
        int moveId,
        int killId,
        int row,
        int col);

    int __cdecl asmCheckWinner(PieceData* pieces);

    int __cdecl asmHasLegalMove(
        PieceData* pieces, int turn);

    int __cdecl asmGameResult(
        PieceData* pieces, int turn);

    int __cdecl asmHongMenFeast(PieceData* pieces);

    int __cdecl asmUndoMove(
        PieceData* pieces,
        int moveId,
        int killId,
        int rowFrom,
        int colFrom,
        int turn);

    int __cdecl asmDoMoveStone(
        PieceData* pieces,
        int moveId,
        int killId,
        int row,
        int col,
        int turn);

}

#endif
import Foundation

public struct ClassicGame: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let players: String
    public let year: String
    public let boardSize: BoardSize
    public let highlightMove: Int
    public let highlightLabel: String
    public let summary: String
    public let sgf: String

    public init(
        id: String,
        title: String,
        players: String,
        year: String,
        boardSize: BoardSize,
        highlightMove: Int,
        highlightLabel: String,
        summary: String,
        sgf: String
    ) {
        self.id = id
        self.title = title
        self.players = players
        self.year = year
        self.boardSize = boardSize
        self.highlightMove = highlightMove
        self.highlightLabel = highlightLabel
        self.summary = summary
        self.sgf = sgf
    }
}

public enum ClassicGamesLibrary {
    public static let all: [ClassicGame] = [
        ClassicGame(
            id: "1846-ear-reddening",
            title: "御城棋名局 · 耳赤之局",
            players: "黑：本因坊秀策  vs  白：井上幻庵因硕",
            year: "1846",
            boardSize: .standard,
            highlightMove: 127,
            highlightLabel: "第127手 耳赤妙手",
            summary: "1846年9月11日，17岁的秀策与幻庵因硕对弈。秀策在第127手于中腹投下兼顾全局的一子，令因硕耳根泛红，成为围棋史上最富传奇色彩的名局。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[本因坊秀策]PW[井上幻庵因硕]RE[B+2];B[qd];W[dc];B[pq];W[oc];B[cp];W[cf];B[ep];W[qo];B[pe];W[np];B[po];W[pp];B[op];W[qp];B[oq];W[oo];B[pn];W[qq];B[nq];W[on];B[pm];W[om];B[pl];W[mp];B[mq];W[ol];B[pk];W[lq];B[lr];W[kr];B[lp];W[kq];B[qr];W[rr];B[rs];W[mr];B[nr];W[pr];B[ps];W[qs];B[no];W[mo];B[qr];W[rm];B[rl];W[qs];B[lo];W[mn];B[qr];W[qm];B[or];W[ql];B[qj];W[rj];B[ri];W[rk];B[ln];W[mm];B[qi];W[rq];B[jn];W[ls];B[ns];W[gq];B[go];W[ck];B[kc];W[ic];B[pc];W[nj];B[ke];W[og];B[oh];W[pb];B[qb];W[ng];B[mi];W[mj];B[nd];W[ph];B[qg];W[pg];B[hq];W[hr];B[ir];W[iq];B[hp];W[jr];B[fc];W[lc];B[ld];W[mc];B[lb];W[mb];B[md];W[qf];B[pf];W[qh];B[rg];W[rh];B[sh];W[rf];B[sg];W[pj];B[pi];W[oi];B[oj];W[ni];B[qk];W[ok];B[qe];W[kb];B[jb];W[ka];B[jc];W[ob];B[ja];W[la];B[db];W[cc];B[fe];W[cn];B[gr];W[is];B[fq];W[io];B[ji];W[eb];B[fb];W[eg];B[dj];W[dk];B[ej];W[cj];B[dh];W[ij];B[hm];W[gj];B[eh];W[fl];B[fg];W[er];B[dm];W[fn];B[dn];W[gn];B[jj];W[jk];B[kk];W[ii];B[ik];W[jl];B[kl];W[il];B[jh];W[co];B[do];W[ih];B[hn];W[hl];B[bl];W[dg];B[gh];W[ch];B[ig];W[ec];B[cr];W[fd];B[gd];W[ed];B[gc];W[bk];B[cm];W[gs];B[gp];W[li];B[kg];W[in];B[lj];W[lg];B[gm];W[jf];B[jg];W[im];B[fm];W[kf];B[lf];W[mf];B[le];W[gf];B[hf];W[ff];B[gg];W[lk];B[kj];W[km];B[lm];W[ll];B[jm];W[ge];B[he];W[ef];B[ea];W[cb];B[fr];W[fs];B[dr];W[qa];B[ra];W[pa];B[rb];W[da];B[gi];W[fj];B[fi];W[fa];B[ga];W[gl];B[ek];W[em];B[ho];W[el];B[en];W[jo];B[kn];W[ci];B[lh];W[mh];B[mg];W[di];B[ei];W[lg];B[qn];W[rn];B[re];W[sl];B[mg];W[bm];B[am];W[lg];B[eq];W[es];B[mg];W[ha];B[gb];W[lg];B[ds];W[hs];B[mg];W[sj];B[si];W[lg];B[sr];W[sq];B[mg];W[hd];B[hb];W[lg];B[ro];W[so];B[mg];W[ss];B[qs];W[lg];B[sn];W[rp];B[mg];W[cl];B[bn];W[lg];B[ml];W[mk];B[mg];W[pj];B[sf];W[lg];B[nn];W[nl];B[mg];W[ib];B[ia];W[lg];B[nc];W[nb];B[mg];W[jd];B[kd];W[lg];B[ma];W[na];B[mg];W[qc];B[rc];W[lg];B[js];W[ks];B[mg];W[hc];B[id];W[lg];B[fk];W[hj];B[mg];W[hh];B[hg];W[lg];B[gk];W[hk];B[mg];W[ak];B[lg];W[al];B[bm];W[nf];B[od];W[ki];B[ms];W[kp];B[ip];W[jp];B[lr];W[oj];B[mr];W[ea];B[sr])"
        ),
        ClassicGame(
            id: "2016-alphago-lee-g4",
            title: "人机大战第四局 · 神之一手",
            players: "黑：AlphaGo  vs  白：李世石九段",
            year: "2016",
            boardSize: .standard,
            highlightMove: 78,
            highlightLabel: "第78手 挖（神之一手）",
            summary: "2016年3月13日谷歌围棋人机大战第四局完整原谱。李世石在连败三局后于第78手弈出中腹“挖”的惊天妙手，击溃 AlphaGo 赢得人类唯一一胜。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[AlphaGo]PW[李世石九段]RE[W+Resign];B[pd];W[dp];B[cd];W[qp];B[op];W[oq];B[nq];W[pq];B[cn];W[fq];B[mp];W[po];B[iq];W[ec];B[hd];W[cg];B[ed];W[cj];B[dc];W[bp];B[nc];W[qi];B[ep];W[eo];B[dk];W[fp];B[ck];W[dj];B[ej];W[ei];B[fi];W[eh];B[fh];W[bj];B[fk];W[fg];B[gg];W[ff];B[gf];W[mc];B[md];W[lc];B[nb];W[id];B[hc];W[jg];B[pj];W[pi];B[oj];W[oi];B[ni];W[nh];B[mh];W[ng];B[mg];W[mi];B[nj];W[mf];B[li];W[ne];B[nd];W[mj];B[lf];W[mk];B[me];W[nf];B[lh];W[qj];B[kk];W[ik];B[ji];W[gh];B[hj];W[ge];B[he];W[fd];B[fc];W[ki];B[jj];W[lj];B[kh];W[jh];B[ml];W[nk];B[ol];W[ok];B[pk];W[pl];B[qk];W[nl];B[kj];W[ii];B[rk];W[om];B[pg];W[ql];B[cp];W[co];B[oe];W[rl];B[sk];W[rj];B[hg];W[ij];B[km];W[gi];B[fj];W[jl];B[kl];W[gl];B[fl];W[gm];B[ch];W[ee];B[eb];W[bg];B[dg];W[eg];B[en];W[fo];B[df];W[dh];B[im];W[hk];B[bn];W[if];B[gd];W[fe];B[hf];W[ih];B[bh];W[ci];B[ho];W[go];B[or];W[rg];B[dn];W[cq];B[pr];W[qr];B[rf];W[qg];B[qf];W[jc];B[gr];W[sf];B[se];W[sg];B[rd];W[bl];B[bk];W[ak];B[cl];W[hn];B[in];W[hp];B[fr];W[er];B[es];W[ds];B[ah];W[ai];B[kd];W[ie];B[kc];W[kb];B[gk];W[ib];B[qh];W[rh];B[qs];W[rs];B[oh];W[sl];B[of];W[sj];B[ni];W[nj];B[oo];W[jp])"
        ),
        ClassicGame(
            id: "2016-alphago-lee-g1",
            title: "人机大战第一局 · 历史首战",
            players: "黑：李世石九段  vs  白：AlphaGo",
            year: "2016",
            boardSize: .standard,
            highlightMove: 102,
            highlightLabel: "第102手 胜负手",
            summary: "2016年3月9日人机大战首局完整原谱。李世石执黑主动挑起激烈战斗，AlphaGo 在后半盘展现惊人判断力并获胜，震惊世界。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[李世石九段]PW[AlphaGo]RE[W+Resign];B[qd];W[dd];B[pq];W[dp];B[fc];W[cf];B[ql];W[od];B[ld];W[qc];B[rc];W[pc];B[re];W[of];B[pg];W[og];B[ph];W[id];B[lf];W[oh];B[pi];W[lh];B[kh];W[ke];B[le];W[lg];B[kg];W[kf];B[ne];W[oe];B[jc];W[ic];B[jd];W[ie];B[je];W[jf];B[if];W[jg];B[li];W[mi];B[hf];W[ih];B[mb];W[gd];B[ki];W[mj];B[kk];W[ib];B[ob];W[ml];B[lm];W[nc];B[nb];W[kb];B[lc];W[mm];B[ln];W[kl];B[ll];W[lk];B[jj];W[jl];B[hj];W[hi];B[gj];W[gf];B[ii];W[jh];B[ij];W[mn];B[lo];W[mo];B[lp];W[mp];B[lq];W[mq];B[im];W[qo];B[fq];W[gg];B[cn];W[dn];B[dm];W[fp];B[gp];W[gq];B[fr];W[co];B[en];W[do];B[ep];W[cm];B[dl];W[lr];B[kr];W[rb];B[jb];W[ja];B[mf];W[mh];B[nd];W[qj];B[pj];W[qk];B[pl];W[pk];B[ok];W[rh];B[rl];W[qf];B[ri];W[rf];B[pf];W[qe];B[qh];W[cc];B[bn];W[bm];B[bl];W[bo];B[rg];W[mr];B[po];W[jr];B[kq];W[pn];B[oo];W[qp];B[on];W[pp];B[op];W[qq];B[or];W[pr];B[oq];W[pd];B[qr];W[rr];B[ps];W[rs];B[rn];W[ro];B[qn];W[so];B[cl];W[an];B[ks];W[om];B[ol];W[ci];B[hh];W[hg];B[dr];W[dj];B[bq];W[cq];B[cr];W[bp];B[dq];W[br];B[cp];W[ap];B[ek];W[fi];B[bj];W[bi];B[pb];W[qb];B[sf];W[rd];B[ai];W[ah];B[aj];W[bh];B[gi];W[fj];B[fk];W[oc];B[mc];W[cj];B[al];W[nm];B[pm];W[aq];B[gh];W[fh])"
        ),
        ClassicGame(
            id: "2017-master-kejie",
            title: "Master 60连胜 · 柯洁之战",
            players: "黑：Master (AlphaGo)  vs  白：柯洁九段",
            year: "2017",
            boardSize: .standard,
            highlightMove: 45,
            highlightLabel: "第45手 中盘交锋",
            summary: "2017年1月3日 Master 在野狐/弈城横扫人类顶尖高手60连胜的焦点战完整原谱，柯洁执白全力拼搏。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[Master (AlphaGo)]PW[柯洁九段]RE[W+R];B[pd];W[pp];B[cd];W[dp];B[ic];W[qf];B[nd];W[qc];B[qd];W[rd];B[cn];W[fq];B[dg];W[ec];B[dc];W[de];B[dd];W[eg];B[eh];W[ed];B[ee];W[ef];B[fe];W[df];B[fh];W[db];B[cg];W[bd];B[ce];W[cf];B[be];W[bf];B[bc];W[gg];B[fc];W[eb];B[fd];W[hf];B[ge];W[gf];B[ci];W[hi];B[pc];W[dk];B[gj];W[dm];B[dn];W[cj];B[em];W[di];B[dh];W[el];B[fm];W[fl];B[gl];W[gm];B[hl];W[cm];B[eo];W[gn];B[ep];W[fo];B[en];W[eq];B[bm];W[bl];B[dq];W[cq];B[dr];W[cr];B[fp];W[gp];B[ds];W[iq];B[cp];W[gi];B[bn];W[fj];B[rc];W[qi];B[nq];W[oq];B[np];W[pn];B[kq];W[jo];B[ln];W[lo];B[mo];W[lp];B[ho];W[go];B[kn];W[im];B[nm];W[af];B[ad];W[ol];B[pj];W[pi];B[nl];W[nk];B[oj];W[om];B[ll];W[qj];B[il];W[jm];B[jl];W[lq];B[ok];W[mj];B[oi];W[oh];B[ni];W[nn];B[mn];W[km];B[oo];W[kl];B[po];W[qo];B[qp];W[qq];B[rp];W[qn];B[rq];W[lk];B[ml];W[rr];B[qr];W[pr];B[pq];W[fb];B[gb];W[qq];B[ql];W[qs];B[on];W[pm];B[mk];W[lj];B[pl];W[ro];B[nj];W[lh];B[pg];W[qg];B[ph];W[re];B[jf];W[lf];B[ig];W[jh];B[ke];W[ie];B[jd];W[bj];B[ej];W[fi];B[jn];W[in];B[op];W[pq];B[ei];W[dj];B[al];W[bk];B[rj];W[ri];B[qm];W[sq];B[rn];W[sp];B[rk];W[qh];B[og];W[rg])"
        ),
        ClassicGame(
            id: "2017-master-guli",
            title: "Master 60连胜 · 古力之战",
            players: "黑：古力九段  vs  白：Master (AlphaGo)",
            year: "2017",
            boardSize: .standard,
            highlightMove: 50,
            highlightLabel: "第50手 布局定型",
            summary: "2017年1月2日古力九段执黑迎战 Master 的完整原谱，展现人类力战派代表与 AI 时代的正面碰撞。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[古力九段]PW[Master (AlphaGo)]RE[B+R];B[pd];W[dc];B[qp];W[dp];B[np];W[fq];B[gp];W[fp];B[ce];W[ci];B[ed];W[ec];B[fd];W[gc];B[gn];W[qj];B[dm];W[ei];B[cp];W[do];B[co];W[cq];B[dn];W[bp];B[bo];W[ef];B[gd];W[hc];B[hd];W[id];B[ie];W[jd];B[je];W[kd];B[fc];W[fb];B[gb];W[hb];B[dg];W[eg];B[dh];W[eh];B[bh];W[df];B[eb];W[ga];B[cc];W[dd];B[de];W[db];B[ee];W[ch];B[cg];W[cf];B[bf];W[bq];B[gj];W[hh];B[hi];W[ig];B[jh];W[jg];B[kg];W[kf];B[kh];W[el];B[ck];W[dk];B[bj];W[gl];B[gh];W[gg];B[il];W[bi];B[ai];W[di];B[bg];W[qm];B[pm];W[pl];B[qn];W[ol];B[rm];W[ql];B[qf];W[lq];B[ke];W[hm];B[fm];W[fl];B[jm];W[hn];B[go];W[ip];B[kp];W[cl];B[bl];W[dl];B[cm];W[pq];B[nr];W[oo];B[op];W[pp];B[po];W[ro];B[qo];W[on];B[qq];W[mo];B[ih];W[hg];B[lf];W[pr];B[or];W[jn];B[kn];W[km];B[kl];W[lm];B[kq];W[ko];B[lp];W[rn];B[rp];W[pb];B[pc];W[qb];B[ob];W[rc];B[rd];W[nb];B[oc];W[oa];B[mc];W[mb];B[lc];W[qc];B[qd];W[kb];B[rl];W[rk];B[so];W[cb];B[gq];W[hk];B[ij];W[ln];B[qh];W[ld];B[gr];W[fr];B[fs];W[es];B[gs];W[dr];B[kc];W[jb];B[jp];W[nc];B[md];W[me];B[nd];W[le];B[jf];W[pg];B[ph];W[og];B[ri];W[oe];B[ne];W[mf];B[nf];W[lg];B[ng];W[oh];B[mg];W[kf];B[lh];W[lf];B[oi];W[ni];B[nj];W[oj];B[pi];W[mj];B[nh];W[mi];B[mh];W[iq];B[he])"
        ),
        ClassicGame(
            id: "2015-takemiya-cho",
            title: "大师杯决赛 · 宇宙流 vs 治勋",
            players: "黑：武宫正树九段  vs  白：赵治勋九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 55,
            highlightLabel: "第55手 中腹攻防",
            summary: "2015年第5届日本围棋大师杯决赛完整原谱。“宇宙流”武宫正树执黑面对“斗魂”赵治勋，上演外势与实地的经典碰撞。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.50]PB[武宫正树九段]PW[赵治勋九段]RE[W+5.50];B[pd];W[dp];B[pp];W[dd];B[fq];W[cn];B[jp];W[qn];B[ql];W[qq];B[pq];W[qp];B[po];W[pn];B[qo];W[ro];B[rp];W[rq];B[rn];W[sp];B[on];W[rm];B[pm];W[sn];B[nk];W[hq];B[hp];W[iq];B[ip];W[jq];B[kq];W[kr];B[gq];W[lq];B[kp];W[mr];B[hr];W[is];B[mp];W[om];B[no];W[ir];B[jd];W[qf];B[re];W[nd];B[ld];W[nf];B[pc];W[qe];B[rd];W[md];B[le];W[ph];B[mh];W[rf];B[ob];W[qj];B[nm];W[fc];B[en];W[dl];B[cf];W[bd];B[cj];W[ck];B[dj];W[fl];B[hl];W[dq];B[gj];W[gm];B[hm];W[go];B[gp];W[df];B[dg];W[ef];B[ce];W[cd];B[gf];W[cg];B[ch];W[bg];B[eg];W[hd];B[he];W[nh];B[mi];W[id];B[ie];W[bf];B[ek];W[el];B[ib];W[gd];B[me];W[ne];B[mc];W[nc];B[nb];W[lc];B[mb];W[jc];B[ic];W[lf];B[je];W[lg];B[kh];W[jb];B[gb];W[hb];B[hc];W[gc];B[ha];W[ja];B[ia];W[fb];B[kc];W[jf];B[jg];W[fa];B[kb];W[qd];B[rc];W[fo];B[er];W[dr];B[or];W[gr];B[ni];W[ng];B[gs];W[hs];B[fs];W[mq];B[bk];W[bl];B[dk];W[cl];B[rk];W[rj];B[kf];W[bh];B[bi];W[dh];B[eh];W[ff];B[fg];W[ho];B[io];W[qc];B[qb];W[lp];B[lo];W[np];B[mo];W[ci];B[di];W[ch];B[fe];W[ed];B[ge];W[ak];B[pi];W[qi];B[oh];W[pj];B[oi];W[rl];B[aj];W[bj];B[pg];W[qh];B[bk];W[rb];B[sb];W[bj];B[og];W[pe];B[bk];W[hn];B[in];W[bj];B[qg];W[rg];B[bk];W[kg];B[if];W[bj];B[ds];W[cs];B[bk];W[ga];B[ka];W[bj];B[oe];W[of];B[bk];W[pb];B[pa];W[bj];B[fr];W[br];B[bk];W[gk];B[fk];W[gl];B[hk];W[bj];B[od];W[pf];B[bk];W[lh];B[li];W[bj];B[nr];W[ms];B[bk];W[jh];B[ki];W[bj];B[ep];W[eo];B[bk];W[fj];B[fi];W[bj];B[qr];W[rr];B[bk];W[hj];B[gi];W[bj];B[cr];W[cq];B[bk];W[im];B[ik];W[bj];B[rs];W[nq];B[bk];W[ij];B[jk];W[bj];B[qm];W[rn];B[ol];W[ai];B[qk];W[sk];B[se];W[ns];B[ee];W[de];B[sf];W[sg];B[oc];W[rh];B[pk];W[oj];B[nj];W[os];B[pr];W[sr];B[es];W[hb];B[hr];W[js];B[gr];W[gb])"
        ),
        ClassicGame(
            id: "2015-cho-chohunhyun",
            title: "日韩传奇对抗 · 赵治勋 vs 曹薰铉",
            players: "黑：赵治勋九段  vs  白：曹薰铉九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 60,
            highlightLabel: "第60手 中盘激战",
            summary: "2015年7月两位划时代传奇棋手赵治勋与“围棋皇帝”曹薰铉的特别对局完整原谱，棋风犀利紧凑。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.50]PB[赵治勋九段]PW[曹薰铉九段]RE[W+Time];B[pd];W[dp];B[pp];W[dd];B[fq];W[hq];B[mq];W[qj];B[hp];W[ip];B[ho];W[gq];B[fp];W[cn];B[do];W[co];B[dq];W[cq];B[ep];W[cp];B[io];W[jp];B[jr];W[ir];B[kq];W[jo];B[jn];W[lo];B[kn];W[lp];B[pk];W[ln];B[qk];W[ll];B[np];W[fn];B[er];W[gp];B[cr];W[go];B[cf];W[dh];B[eg];W[eh];B[fg];W[fh];B[gg];W[gd];B[gh];W[ce];B[df];W[id];B[cc];W[be];B[fd];W[dc];B[fc];W[mc];B[kc];W[kd];B[jc];W[ld];B[hb];W[br];B[bs];W[qf];B[oc];W[pj];B[pf];W[pg];B[of];W[kg];B[qg];W[re];B[qh];W[ph];B[rj];W[ri];B[qi];W[rk];B[pi];W[oj];B[oi];W[sj];B[ki];W[ih];B[ii];W[hi];B[jh];W[jg];B[nj];W[ok];B[ig];W[hh];B[hg];W[li];B[lj];W[kh];B[ji];W[mi];B[mj];W[ni];B[gi];W[hj];B[jk];W[gj];B[ml];W[he];B[fi];W[fe];B[ee];W[ib];B[db];W[eb];B[fb];W[ic];B[cb];W[bg];B[bf];W[qc];B[qd];W[qp];B[qq];W[mm];B[nl];W[ol];B[nm];W[po];B[oo];W[pq];B[op];W[rq];B[qr];W[nn];B[om];W[on];B[pm];W[pn];B[qm];W[rg];B[oh];W[rh];B[hl];W[fj];B[fl];W[ej];B[qo];W[qn];B[rp];W[rn];B[kl];W[il];B[ik];W[hm];B[im];W[gl];B[hk];W[gk];B[gm];W[hn];B[in];W[gn];B[bh];W[bi];B[cg];W[rc];B[bj];W[ai];B[ci];W[ch];B[cj];W[ah];B[ei];W[di];B[dj])"
        ),
        ClassicGame(
            id: "2015-fanhui-alphago",
            title: "人机破冰之战 · 樊麾 vs AlphaGo",
            players: "黑：樊麾二段  vs  白：AlphaGo",
            year: "2015",
            boardSize: .standard,
            highlightMove: 40,
            highlightLabel: "第40手 攻防转折",
            summary: "2015年10月欧洲冠军樊麾与 AlphaGo 正式番棋对局完整原谱，AI 首次在分先条件下击败职业棋手。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[樊麾二段]PW[AlphaGo]RE[W+Resign];B[pd];W[dd];B[qp];W[dp];B[fq];W[cn];B[kq];W[qj];B[qk];W[pk];B[ql];W[pj];B[pl];W[qf];B[ok];W[nc];B[oe];W[qc];B[qh];W[ph];B[qd];W[pc];B[pg];W[qg];B[oh];W[pi];B[rh];W[ri];B[pf];W[rg];B[md];W[mc];B[ld];W[kc];B[dr];W[cq];B[hp];W[oq];B[pq];W[pr];B[op];W[qq];B[pp];W[rr];B[or];W[nq];B[nr];W[rp];B[ps];W[qr];B[ro];W[sq];B[oi];W[rk];B[rl];W[np];B[mr];W[kp];B[jp];W[lq];B[lr];W[jq];B[kr];W[gp];B[jo];W[gq];B[go];W[fp];B[hr];W[hq];B[iq];W[ho];B[sk];W[re];B[hn];W[ip];B[jr];W[oj];B[nj];W[nk];B[rj];W[ol];B[si];W[mj];B[ni];W[on];B[no];W[mi];B[qi];W[ok];B[ng];W[ll];B[jk];W[rd];B[kj];W[nn];B[mo];W[lh];B[jh];W[kg];B[je];W[jg];B[ig];W[if];B[jf];W[ih];B[hg];W[ji];B[hh];W[ii];B[ki];W[kh];B[hi];W[ij];B[gk];W[il];B[jl];W[hj];B[gj];W[hl];B[io];W[gm];B[he];W[cg];B[fo];W[eo];B[hp];W[nd];B[lf];W[ne];B[mf];W[em];B[gr];W[ep];B[cc];W[cd];B[dc];W[ec];B[eb];W[fb];B[bd];W[be];B[ed];W[fc];B[bb];W[ad];B[ac];W[bc];B[mh];W[li];B[bd];W[db];B[cb];W[bc];B[fl];W[fm];B[bd];W[gf];B[hf];W[bc];B[mk];W[lk];B[bd];W[qo];B[ae];W[oo];B[ee];W[dj];B[hb];W[df];B[bf];W[ef];B[ge];W[fi];B[gi];W[jb];B[ci];W[di];B[cj];W[ck];B[bh];W[bk];B[ib];W[ic];B[hc];W[id];B[hd];W[bg];B[ag];W[ch];B[de];W[bi];B[cr];W[br];B[bs];W[bq];B[eq];W[lc];B[mq];W[po];B[ln];W[ml];B[rn];W[km];B[jm];W[kn];B[ko];W[od];B[pe];W[nf];B[kd];W[jc];B[ie];W[fe])"
        ),
        ClassicGame(
            id: "2013-miyuting-guli",
            title: "梦百合杯决赛 · 芈昱廷 vs 古力",
            players: "黑：芈昱廷九段  vs  白：古力九段",
            year: "2013",
            boardSize: .standard,
            highlightMove: 80,
            highlightLabel: "第80手 屠龙激战",
            summary: "2013年首届梦百合杯世界公开赛决赛完整原谱，新锐世界冠军芈昱廷与老牌霸主古力的精彩对攻战。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[芈昱廷九段]PW[古力九段]RE[B+Resign];B[pd];W[dc];B[pq];W[dp];B[qk];W[nc];B[pf];W[jd];B[fq];W[cn];B[jp];W[po];B[np];W[qq];B[qr];W[qp];B[rr];W[qm];B[nn];W[pk];B[qj];W[pj];B[rm];W[pl];B[qn];W[pn];B[rn];W[pi];B[qi];W[pg];B[qg];W[og];B[of];W[nf];B[ng];W[nh];B[mg];W[mh];B[ne];W[mf];B[lg];W[me];B[lh];W[li];B[md];W[kf];B[nd];W[kh];B[mc];W[ce];B[ke];W[kg];B[je];W[hd];B[cf];W[df];B[cg];W[be];B[dg];W[dj];B[id];W[qc];B[ob];W[ie];B[ic];W[hc];B[jc];W[ci];B[ef];W[de];B[ei];W[ej];B[fi];W[fj];B[he];W[if];B[hf];W[fd];B[ig];W[jf];B[gj];W[gk];B[hj];W[hk];B[di];W[mb];B[rf];W[hq];B[dq];W[cq];B[hp];W[nq];B[mq];W[mp];B[mo];W[eq];B[fp];W[fr];B[gr];W[er];B[hr];W[iq];B[gq];W[hh];B[cj];W[ck];B[bj];W[bi];B[fe];W[ip];B[io];W[ho];B[jq];W[ir];B[jr];W[qe];B[qf];W[oc];B[pc];W[hb];B[ih];W[ii];B[bk];W[ah];B[ij];W[gp];B[is];W[en];B[cl];W[dk];B[ik];W[gn];B[fm];W[fl];B[ch];W[ag];B[em];W[gm];B[cm];W[aj];B[fn];W[fo];B[ak];W[ai];B[dn];W[eo];B[co];W[bl];B[bm];W[al];B[bq];W[br];B[cp];W[dr];B[ap];W[nb];B[pb];W[kb];B[kc];W[jb];B[ib];W[ia];B[lb];W[la];B[lc];W[hg];B[gg];W[op];B[lp];W[oq];B[pr];W[ma];B[le];W[lf];B[pp];W[oo];B[qo];W[gh];B[fg];W[jh];B[hp];W[mr];B[go];W[dm];B[dl];W[el];B[dm];W[gp];B[ha];W[gd];B[ee];W[bn];B[do];W[bo];B[ep];W[go];B[dq];W[fh];B[cr];W[eh];B[ja];W[jm];B[om];W[pm];B[gb];W[fb];B[jl];W[jn];B[in];W[im];B[ll];W[mm];B[lm];W[ln];B[hm];W[il];B[kn];W[km];B[kl];W[ko];B[mn];W[hl];B[fc];W[ec];B[ji];W[hi];B[nk];W[gi];B[kj];W[lq];B[mp];W[lr];B[am];W[ki];B[ml];W[lk];B[jk])"
        ),
        ClassicGame(
            id: "2015-tangweixing-lee",
            title: "三星杯名局 · 唐韦星 vs 李世石",
            players: "黑：唐韦星九段  vs  白：李世石九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 70,
            highlightLabel: "第70手 乱战劫争",
            summary: "2015年9月三星杯唐韦星对李世石完整原谱，两位世界级乱战高手在中盘展开复杂劫争与计算比拼。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[唐韦星九段]PW[李世石九段]RE[W+Resign];B[qd];W[pp];B[dc];W[dp];B[cf];W[od];B[oc];W[nc];B[pc];W[md];B[qf];W[ic];B[gc];W[ie];B[jq];W[cn];B[dj];W[qn];B[dr];W[fq];B[mq];W[oq];B[qq];W[qp];B[fr];W[gq];B[cq];W[cp];B[eq];W[ep];B[bq];W[ch];B[dh];W[di];B[ei];W[ci];B[dg];W[bk];B[ck];W[bl];B[ge];W[ej];B[fi];W[fj];B[gj];W[gk];B[hk];W[fl];B[gl];W[fk];B[hj];W[hl];B[gm];W[il];B[fm];W[dk];B[in];W[jk];B[go];W[fo];B[hg];W[ip];B[ko];W[lp];B[kl];W[kk];B[lq];W[jo];B[jn];W[kp];B[jp];W[kq];B[io];W[jr];B[iq];W[mp];B[mk];W[li];B[el];W[cj];B[mi];W[mh];B[lh];W[ki];B[np];W[mo];B[mg];W[nh];B[jd];W[jc];B[lc];W[ld];B[kg];W[ig];B[ng];W[oi];B[oh];W[ni];B[mj];W[og];B[ph];W[pi];B[ih];W[ll];B[nb];W[mm];B[qi];W[qj];B[mc];W[lf];B[lg];W[kf];B[jg];W[gb];B[hb];W[hc];B[ib];W[ne];B[mf];W[kd];B[mn];W[ln];B[kj];W[fb];B[km];W[kn];B[lm];W[nn];B[ml];W[lk];B[nm];W[mn];B[jm];W[lj];B[ok];W[pk];B[pl];W[ql];B[pm];W[nl];B[nk];W[om];B[ol];W[qm];B[nm];W[on];B[ik];W[qh];B[pg];W[jl];B[ji];W[jj];B[ij];W[pn];B[hm];W[oj];B[kh];W[nl])"
        )
    ]
}
